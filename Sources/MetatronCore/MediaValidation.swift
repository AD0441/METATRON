import AVFoundation
import Foundation

public struct MediaSnapshot: Sendable, Equatable {
    public let duration: Double
    public let videoTracks: Int
    public let audioTracks: Int
    public let width: Int
    public let height: Int
    public let audioChannels: Int?
    public init(duration: Double, videoTracks: Int, audioTracks: Int, width: Int = 0, height: Int = 0, audioChannels: Int? = nil) {
        self.duration = duration; self.videoTracks = videoTracks; self.audioTracks = audioTracks
        self.width = width; self.height = height; self.audioChannels = audioChannels
    }
}

/// Checks the requested result, rather than treating a successful encoder exit as proof of content.
public struct MediaExpectation: Sendable {
    public enum Audio: Sendable { case required, absent }
    public let duration: Double
    public let video: Bool
    public let audio: Audio
    public var width: Int = 0
    public var height: Int = 0
    public var mayReduceDimensions = false
    public var channels: Int? = nil
    public init(duration: Double, video: Bool, audio: Audio) { self.duration = duration; self.video = video; self.audio = audio }
    public static func preserving(_ source: MediaSnapshot, outputKind: FileKind, removeAudio: Bool = false, mayReduceDimensions: Bool = false) -> Self {
        var expected = Self(duration: source.duration, video: outputKind == .video,
                            audio: removeAudio || (outputKind == .video && source.audioTracks == 0) ? .absent : .required)
        if expected.video { expected.width = source.width; expected.height = source.height }
        expected.mayReduceDimensions = mayReduceDimensions
        return expected
    }
    public func validate(_ result: MediaSnapshot) throws {
        guard duration.isFinite, duration > 0, result.duration.isFinite, result.duration > 0 else { throw MetatronError.badData("El medio no tiene una duración válida.") }
        let tolerance = max(0.1, min(0.5, duration * 0.02))
        guard abs(result.duration - duration) <= tolerance else { throw MetatronError.badData("La duración del resultado no coincide con la operación solicitada. Se conserva el original.") }
        guard video ? result.videoTracks > 0 : result.videoTracks == 0 else { throw MetatronError.badData("Las pistas de vídeo del resultado no corresponden a la operación.") }
        switch audio {
        case .required: guard result.audioTracks > 0 else { throw MetatronError.badData("El resultado perdió la pista de audio esperada.") }
        case .absent: guard result.audioTracks == 0 else { throw MetatronError.badData("El resultado conserva audio que debía estar ausente.") }
        }
        if video {
            guard result.width > 0, result.height > 0 else { throw MetatronError.badData("El vídeo no tiene dimensiones válidas.") }
            if width > 0, height > 0 {
                let dimensionsMatch = mayReduceDimensions
                    ? result.width <= width + 2 && result.height <= height + 2 && abs(Double(result.width) / Double(result.height) - Double(width) / Double(height)) <= 0.03
                    : abs(result.width - width) <= 2 && abs(result.height - height) <= 2
                guard dimensionsMatch else { throw MetatronError.badData("Las dimensiones del vídeo cambiaron fuera de lo solicitado.") }
            }
        }
        if let channels { guard result.audioChannels == channels else { throw MetatronError.badData("El número de canales de audio no coincide con lo solicitado.") } }
    }
}

public enum MediaValidation {
    public static func inspect(_ url: URL) async throws -> MediaSnapshot {
        try Task.checkCancellation()
        do {
            let asset = AVURLAsset(url: url)
            guard try await asset.load(.isReadable) else { throw MetatronError.unreadable(url) }
            let duration = try await asset.load(.duration).seconds
            let video = try await asset.loadTracks(withMediaType: .video)
            let audio = try await asset.loadTracks(withMediaType: .audio)
            var width = 0, height = 0, channels: Int?
            if let track = video.first {
                let size = try await track.load(.naturalSize)
                let transform = try await track.load(.preferredTransform)
                let display = CGRect(origin: .zero, size: size).applying(transform).size
                guard display.width.isFinite, display.height.isFinite else { throw MetatronError.unreadable(url) }
                width = Int(abs(display.width).rounded()); height = Int(abs(display.height).rounded())
            }
            if let track = audio.first, let format = try await track.load(.formatDescriptions).first,
               let description = CMAudioFormatDescriptionGetStreamBasicDescription(format) { channels = Int(description.pointee.mChannelsPerFrame) }
            guard let track = video.first ?? audio.first else { throw MetatronError.unreadable(url) }
            let reader = try AVAssetReader(asset: asset)
            let sample = AVAssetReaderTrackOutput(track: track, outputSettings: nil)
            guard reader.canAdd(sample) else { throw MetatronError.unreadable(url) }
            reader.add(sample)
            defer { reader.cancelReading() }
            guard reader.startReading(), sample.copyNextSampleBuffer() != nil else { throw MetatronError.unreadable(url) }
            let result = MediaSnapshot(duration: duration, videoTracks: video.count, audioTracks: audio.count, width: width, height: height, audioChannels: channels)
            try basic(result); try Task.checkCancellation(); return result
        } catch is CancellationError { throw CancellationError() }
        catch { return try await probe(url) }
    }
    public static func verify(_ url: URL, expected: MediaExpectation) async throws { try expected.validate(await inspect(url)) }
    private static func basic(_ result: MediaSnapshot) throws {
        guard result.duration.isFinite, result.duration > 0, result.videoTracks + result.audioTracks > 0,
              result.videoTracks == 0 || (result.width > 0 && result.height > 0) else { throw MetatronError.badData("El medio no contiene pistas y duración legibles.") }
    }
    private static func probe(_ url: URL) async throws -> MediaSnapshot {
        let paths = [Engines.current.ffmpeg?.deletingLastPathComponent().appendingPathComponent("ffprobe"), URL(fileURLWithPath: "/opt/homebrew/bin/ffprobe"), URL(fileURLWithPath: "/usr/local/bin/ffprobe")].compactMap { $0 }
        guard let tool = paths.first(where: { FileManager.default.isExecutableFile(atPath: $0.path) }) else { throw MetatronError.badData("No se pudo verificar el medio con AVFoundation. Este formato requiere ffprobe local junto a FFmpeg.") }
        let text = try await Engines.run(tool, ["-v", "error", "-read_intervals", "%+#1", "-count_packets", "-show_entries", "format=duration:stream=codec_type,width,height,channels,duration,nb_read_packets", "-of", "json", url.path])
        struct Stream: Decodable { let codec_type: String?; let width: Int?; let height: Int?; let channels: Int?; let duration: String?; let nb_read_packets: String? }
        struct Format: Decodable { let duration: String? }
        struct Probe: Decodable { let streams: [Stream]; let format: Format? }
        let metadata = try JSONDecoder().decode(Probe.self, from: Data(text.utf8))
        let video = metadata.streams.filter { $0.codec_type == "video" }; let audio = metadata.streams.filter { $0.codec_type == "audio" }
        guard metadata.streams.contains(where: { Int($0.nb_read_packets ?? "0") ?? 0 > 0 }) else { throw MetatronError.unreadable(url) }
        let duration = Double(metadata.format?.duration ?? "") ?? metadata.streams.compactMap { Double($0.duration ?? "") }.max() ?? 0
        let result = MediaSnapshot(duration: duration, videoTracks: video.count, audioTracks: audio.count, width: video.first?.width ?? 0, height: video.first?.height ?? 0, audioChannels: audio.first?.channels)
        try basic(result); return result
    }
}
