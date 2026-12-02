import AVFoundation
import Foundation
import Testing
@testable import MetatronCore

struct MediaValidationTests {
    @Test func durationAndTracksAreAnExplicitContract() throws {
        let source = MediaSnapshot(duration: 10, videoTracks: 1, audioTracks: 1, width: 320, height: 240, audioChannels: 2)
        let preserve = MediaExpectation.preserving(source, outputKind: .video)
        try preserve.validate(source)
        #expect(throws: MetatronError.self) { try preserve.validate(.init(duration: 5, videoTracks: 1, audioTracks: 1, width: 320, height: 240)) }
        #expect(throws: MetatronError.self) { try preserve.validate(.init(duration: 10, videoTracks: 1, audioTracks: 0, width: 320, height: 240)) }
        #expect(throws: MetatronError.self) { try preserve.validate(.init(duration: 10, videoTracks: 0, audioTracks: 1)) }
        #expect(throws: MetatronError.self) { try preserve.validate(.init(duration: 10, videoTracks: 1, audioTracks: 1, width: 160, height: 120)) }
        var compressed = preserve; compressed.mayReduceDimensions = true
        try compressed.validate(.init(duration: 10, videoTracks: 1, audioTracks: 1, width: 160, height: 120))
        #expect(throws: MetatronError.self) { try compressed.validate(.init(duration: 10, videoTracks: 1, audioTracks: 1, width: 160, height: 90)) }
    }
    @Test func intentionalMuteTrimJoinAndMonoUseTheirOwnExpectations() throws {
        let source = MediaSnapshot(duration: 10, videoTracks: 1, audioTracks: 1, width: 320, height: 240)
        let muted = MediaExpectation.preserving(source, outputKind: .video, removeAudio: true)
        try muted.validate(.init(duration: 10, videoTracks: 1, audioTracks: 0, width: 320, height: 240))
        #expect(throws: MetatronError.self) { try muted.validate(source) }
        let trimmed = MediaExpectation(duration: 2, video: true, audio: .required)
        try trimmed.validate(.init(duration: 2, videoTracks: 1, audioTracks: 1, width: 320, height: 240))
        #expect(throws: MetatronError.self) { try trimmed.validate(source) }
        let joined = MediaExpectation(duration: 20, video: true, audio: .required)
        #expect(throws: MetatronError.self) { try joined.validate(source) }
        var mono = MediaExpectation(duration: 10, video: false, audio: .required); mono.channels = 1
        try mono.validate(.init(duration: 10, videoTracks: 0, audioTracks: 1, audioChannels: 1))
        #expect(throws: MetatronError.self) { try mono.validate(.init(duration: 10, videoTracks: 0, audioTracks: 1, audioChannels: 2)) }
    }
    @Test(arguments: [0.0, -1, Double.nan, Double.infinity])
    func invalidDurationIsRejected(_ duration: Double) {
        let expected = MediaExpectation(duration: 2, video: false, audio: .required)
        #expect(throws: MetatronError.self) { try expected.validate(.init(duration: duration, videoTracks: 0, audioTracks: 1)) }
    }
    @Test(arguments: [16_000.0, 44_100, 48_000]) func nativeAudioRoundTripHasDurationAndAudioAndKeepsTheSource(_ rate: Double) async throws {
        let fixture = try MediaFixture(); defer { fixture.clean() }
        let source = try fixture.audio(rate: rate)
        let bytes = try Data(contentsOf: source)
        let target = fixture.directory.appendingPathComponent("converted.m4a")
        try await Media.convertAudio(source, to: target, format: .m4a)
        let inspected = try await MediaValidation.inspect(target)
        #expect(abs(inspected.duration - 2) < 0.1)
        #expect(inspected.audioTracks > 0 && inspected.videoTracks == 0)
        #expect(try Data(contentsOf: source) == bytes)
    }
    @Test func nativeVideoMuteTrimJoinAndWrongDurationAreChecked() async throws {
        let fixture = try MediaFixture(); defer { fixture.clean() }
        let video = try await fixture.video()
        let source = try await MediaValidation.inspect(video)
        let audio = try fixture.audio(rate: 44_100)
        let composition = AVMutableComposition()
        let asset = AVURLAsset(url: video)
        let track = try #require(try await asset.loadTracks(withMediaType: .video).first)
        let v = try #require(composition.addMutableTrack(withMediaType: .video, preferredTrackID: kCMPersistentTrackID_Invalid))
        try v.insertTimeRange(CMTimeRange(start: .zero, duration: CMTime(seconds: source.duration, preferredTimescale: 600)), of: track, at: .zero)
        let a = try #require(composition.addMutableTrack(withMediaType: .audio, preferredTrackID: kCMPersistentTrackID_Invalid))
        let audioAsset = AVURLAsset(url: audio)
        let audioTrack = try #require(try await audioAsset.loadTracks(withMediaType: .audio).first)
        try a.insertTimeRange(CMTimeRange(start: .zero, duration: CMTime(seconds: source.duration, preferredTimescale: 600)), of: audioTrack, at: .zero)
        let av = fixture.directory.appendingPathComponent("with-audio.mp4")
        let session = try #require(AVAssetExportSession(asset: composition, presetName: AVAssetExportPresetHighestQuality))
        session.outputURL = av; session.outputFileType = .mp4
        await session.export(); try #require(session.status == .completed)
        let original = try await MediaValidation.inspect(av)
        #expect(original.audioTracks == 1)
        let muted = fixture.directory.appendingPathComponent("muted.mp4")
        try await Media.exportVideo(av, to: muted, format: .mp4, removeAudio: true)
        #expect(try await MediaValidation.inspect(muted).audioTracks == 0)
        let trimFolder = fixture.directory.appendingPathComponent("trim")
        try FileManager.default.createDirectory(at: trimFolder, withIntermediateDirectories: true)
        let trimmed = try await ExtendedMedia.run("trimVideo", inputs: [av], value: 0, text: "0,0.5", directory: trimFolder)
        #expect(abs(try await MediaValidation.inspect(trimmed[0]).duration - 0.5) < 0.1)
        let joined = try await ExtendedMedia.run("joinVideo", inputs: [av, av], value: 0, text: "", directory: fixture.directory)
        #expect(abs(try await MediaValidation.inspect(joined[0]).duration - 2 * original.duration) < 0.1)
        await #expect(throws: MetatronError.self) { try await MediaValidation.verify(trimmed[0], expected: .preserving(original, outputKind: .video)) }
        await #expect(throws: MetatronError.self) { try await MediaValidation.verify(muted, expected: .preserving(original, outputKind: .video)) }
    }
    @Test func homonymousClipsKeepDistinctTrimmedOutputs() async throws {
        let fixture = try MediaFixture(); defer { fixture.clean() }
        let source = try await fixture.video()
        var inputs: [URL] = []
        for name in ["left", "right"] {
            let folder = fixture.directory.appendingPathComponent(name, isDirectory: true)
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            let clip = folder.appendingPathComponent("same.mp4")
            try FileManager.default.copyItem(at: source, to: clip); inputs.append(clip)
        }
        let output = fixture.directory.appendingPathComponent("trimmed", isDirectory: true)
        try FileManager.default.createDirectory(at: output, withIntermediateDirectories: true)
        let results = try await ExtendedMedia.run("trimVideo", inputs: inputs, value: 0, text: "0,0.5", directory: output)
        #expect(Set(results).count == 2)
        for url in results { #expect(abs(try await MediaValidation.inspect(url).duration - 0.5) < 0.1) }
    }
    @Test(.enabled(if: Engines.current.ffmpeg != nil, "FFmpeg is optional"), arguments: ["normalizeAudio", "monoAudio"])
    func homonymousAudioInputsKeepSeparateOutputs(_ operation: String) async throws {
        let fixture = try MediaFixture(); defer { fixture.clean() }
        let source = try fixture.audio(rate: 44_100)
        var inputs: [URL] = []
        for name in ["left", "right"] {
            let folder = fixture.directory.appendingPathComponent(name, isDirectory: true)
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            let audio = folder.appendingPathComponent("same.wav")
            try FileManager.default.copyItem(at: source, to: audio); inputs.append(audio)
        }
        let output = fixture.directory.appendingPathComponent("converted", isDirectory: true)
        try FileManager.default.createDirectory(at: output, withIntermediateDirectories: true)
        let results = try await ExtendedMedia.run(operation, inputs: inputs, value: 0, text: "", directory: output)
        #expect(Set(results).count == 2)
        for url in results { #expect(try await MediaValidation.inspect(url).audioTracks > 0) }
    }

}

private struct MediaFixture {
    let directory: URL
    init() throws { directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString); try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true) }
    func clean() { try? FileManager.default.removeItem(at: directory) }
    func audio(rate: Double = 16_000) throws -> URL {
        let format = try #require(AVAudioFormat(standardFormatWithSampleRate: rate, channels: 2))
        let fileURL = directory.appendingPathComponent("source.wav")
        let file = try AVAudioFile(forWriting: fileURL, settings: format.settings)
        let count = Int(rate * 2)
        let buffer = try #require(AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(count))); buffer.frameLength = AVAudioFrameCount(count)
        let channels = try #require(buffer.floatChannelData)
        for channel in 0..<2 { for frame in 0..<count { channels[channel][frame] = sin(Float(frame) * 2 * .pi * 440 / Float(rate)) * 0.2 } }
        try file.write(from: buffer); return fileURL
    }
    func video() async throws -> URL {
        let url = directory.appendingPathComponent("source.mp4")
        let writer = try AVAssetWriter(outputURL: url, fileType: .mp4)
        let input = AVAssetWriterInput(mediaType: .video, outputSettings: [AVVideoCodecKey: AVVideoCodecType.h264, AVVideoWidthKey: 160, AVVideoHeightKey: 120])
        let adaptor = AVAssetWriterInputPixelBufferAdaptor(assetWriterInput: input, sourcePixelBufferAttributes: [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32ARGB, kCVPixelBufferWidthKey as String: 160, kCVPixelBufferHeightKey as String: 120])
        writer.add(input); try #require(writer.startWriting()); writer.startSession(atSourceTime: .zero)
        for frame in 0..<30 {
            while !input.isReadyForMoreMediaData {
                try #require(writer.status == .writing)
                try await Task.sleep(for: .milliseconds(1))
            }
            let pool = try #require(adaptor.pixelBufferPool)
            var buffer: CVPixelBuffer?
            try #require(CVPixelBufferPoolCreatePixelBuffer(nil, pool, &buffer) == kCVReturnSuccess)
            let pixel = try #require(buffer)
            CVPixelBufferLockBaseAddress(pixel, [])
            memset(CVPixelBufferGetBaseAddress(pixel), 80, CVPixelBufferGetDataSize(pixel))
            CVPixelBufferUnlockBaseAddress(pixel, [])
            try #require(adaptor.append(pixel, withPresentationTime: CMTime(value: Int64(frame), timescale: 30)))
        }
        input.markAsFinished(); await writer.finishWriting(); try #require(writer.status == .completed)
        return url
    }
}
