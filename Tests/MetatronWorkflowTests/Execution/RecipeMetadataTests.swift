import CoreGraphics
import Foundation
import ImageIO
import MetatronCore
import MetatronWorkflow
import Testing

struct RecipeMetadataTests {
    @Test(arguments: [true, false], ["targetSize", "resize", "resizeThenLimit"])
    func imageRecipesHonorMetadataPreference(preserve: Bool, operation: String) async throws {
        let fixture = try Fixtures()
        defer { fixture.clean() }
        let source = try taggedImage(in: fixture.directory, orientation: 6)
        let before = try FileIntegrity.digest(source)
        let input = try properties(source)
        #expect(exif(input)[kCGImagePropertyExifUserComment] as? String == marker)
        #expect(input[kCGImagePropertyGPSDictionary] != nil)
        #expect(input[kCGImagePropertyOrientation] as? Int == 6)
        #expect(try xmpMarker(source) == marker)
        #expect(try xmpValue(source, path: "tiff:ImageWidth") == "256")
        #expect(try xmpValue(source, path: "tiff:ImageLength") == "128")
        let steps: [RecipeStep] = switch operation {
        case "resize": [.init(action: "resize", number: 100)]
        case "resizeThenLimit": [.init(action: "resize", number: 100), .init(action: "targetSize", number: 500)]
        default: [.init(action: "targetSize", number: 500)]
        }
        var recipe = Recipe(name: "Size", steps: steps, preserveMetadata: preserve)
        recipe.writeReceipt = false
        let result = try await RecipeExecutor.execute(inputs: [source], recipe: recipe)
        let output = try #require(result.files.first)
        let actual = try properties(output.url)
        let pixels = try Images.load(output.url).image
        #expect(output.bytes <= 500_000)
        #expect(pixels.width == (operation == "targetSize" ? 128 : 50))
        #expect(pixels.height == (operation == "targetSize" ? 256 : 100))
        #expect((actual[kCGImagePropertyOrientation] as? Int ?? 1) == 1)
        #expect(exif(actual)[kCGImagePropertyExifUserComment] as? String == (preserve ? marker : nil))
        #expect((actual[kCGImagePropertyGPSDictionary] != nil) == preserve)
        #expect(try xmpMarker(output.url) == (preserve ? marker : nil))
        if preserve {
            #expect(exif(actual)[kCGImagePropertyExifPixelXDimension] as? Int == pixels.width)
            #expect(exif(actual)[kCGImagePropertyExifPixelYDimension] as? Int == pixels.height)
            let tiffWidth = try xmpValue(output.url, path: "tiff:ImageWidth")
            let tiffLength = try xmpValue(output.url, path: "tiff:ImageLength")
            if operation == "resize" {
                #expect(tiffWidth == String(pixels.width))
                #expect(tiffLength == String(pixels.height))
            } else {
                // ImageIO's JPEG encoder omits these TIFF aliases; retained aliases must be current.
                #expect(tiffWidth == nil || tiffWidth == String(pixels.width))
                #expect(tiffLength == nil || tiffLength == String(pixels.height))
            }
        }
        #expect(try FileIntegrity.digest(source) == before)
    }

    @Test func dimensionReductionUpdatesRetainedMetadata() async throws {
        let fixture = try Fixtures()
        defer { fixture.clean() }
        let source = try taggedImage(in: fixture.directory, width: 512, height: 256, noise: true)
        let before = try FileIntegrity.digest(source)
        let loaded = try Images.load(source)
        let reference = fixture.directory.appendingPathComponent("reference.jpg")
        try Images.write(loaded.image, to: reference, format: .jpg, quality: 0.3, properties: loaded.properties)
        let limit = max(1_000, FileIntegrity.bytes(reference) / 2)
        var recipe = Recipe(name: "Reduce", steps: [.init(action: "targetSize", number: Double(limit) / 1_000)])
        recipe.writeReceipt = false
        let result = try await RecipeExecutor.execute(inputs: [source], recipe: recipe)
        let output = try #require(result.files.first)
        let pixels = try Images.load(output.url).image
        let tags = exif(try properties(output.url))
        #expect(output.bytes <= limit)
        #expect(pixels.width < 512 && pixels.height < 256)
        #expect(tags[kCGImagePropertyExifUserComment] as? String == marker)
        #expect(tags[kCGImagePropertyExifPixelXDimension] as? Int == pixels.width)
        #expect(tags[kCGImagePropertyExifPixelYDimension] as? Int == pixels.height)
        #expect(try FileIntegrity.digest(source) == before)
    }

    @Test func impossibleBudgetDoesNotSilentlyDiscardMetadataOrPublish() async throws {
        let fixture = try Fixtures()
        defer { fixture.clean() }
        let comment = String(repeating: "metadata", count: 2_000)
        let source = try taggedImage(in: fixture.directory, width: 8, height: 8, comment: comment)
        #expect(exif(try properties(source))[kCGImagePropertyExifUserComment] as? String == comment)
        let before = try FileIntegrity.digest(source)
        let destination = fixture.directory.appendingPathComponent("output")
        var recipe = Recipe(name: "Too small", steps: [.init(action: "targetSize", number: 1)], folderPath: destination.path)
        recipe.writeReceipt = false
        await #expect(throws: WorkflowError.self) {
            try await RecipeExecutor.execute(inputs: [source], recipe: recipe)
        }
        #expect((try? FileManager.default.contentsOfDirectory(atPath: destination.path))?.isEmpty ?? true)
        #expect(try FileIntegrity.digest(source) == before)
        recipe.preserveMetadata = false
        let stripped = try await RecipeExecutor.execute(inputs: [source], recipe: recipe)
        #expect(try #require(stripped.files.first).bytes <= 1_000)
    }

    @Test func explicitStrippingIsNotReversedByTargetSize() async throws {
        let fixture = try Fixtures()
        defer { fixture.clean() }
        let source = try taggedImage(in: fixture.directory)
        var recipe = Recipe(name: "Strip then limit", steps: [.init(action: "tool.stripMetadata"), .init(action: "targetSize", number: 500)])
        recipe.writeReceipt = false
        let result = try await RecipeExecutor.execute(inputs: [source], recipe: recipe)
        let output = try #require(result.files.first)
        let actual = try properties(output.url)
        #expect(exif(actual)[kCGImagePropertyExifUserComment] == nil)
        #expect(actual[kCGImagePropertyGPSDictionary] == nil)
    }

    @Test func cancellationAfterTargetSizePublishesNothing() async throws {
        let fixture = try Fixtures()
        defer { fixture.clean() }
        let source = try taggedImage(in: fixture.directory)
        let before = try FileIntegrity.digest(source)
        let destination = fixture.directory.appendingPathComponent("output")
        var recipe = Recipe(name: "Cancel", steps: [.init(action: "targetSize", number: 500)], folderPath: destination.path)
        recipe.writeReceipt = false
        let configured = recipe
        let operation = Task {
            try await RecipeExecutor.execute(inputs: [source], recipe: configured) { message in
                if message == "Verificando y publicando" { withUnsafeCurrentTask { $0?.cancel() } }
            }
        }
        await #expect(throws: CancellationError.self) { try await operation.value }
        #expect((try? FileManager.default.contentsOfDirectory(atPath: destination.path))?.isEmpty ?? true)
        #expect(try FileIntegrity.digest(source) == before)
    }

    private let marker = "METATRON_METADATA_KEEP"

    private func taggedImage(in directory: URL, width: Int = 256, height: Int = 128, orientation: Int = 1, noise: Bool = false, comment: String? = nil) throws -> URL {
        let context = try #require(CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue))
        if noise {
            let bytes = try #require(context.data).assumingMemoryBound(to: UInt8.self)
            var seed: UInt64 = 42
            for index in 0..<(width * height * 4) {
                seed = seed &* 6_364_136_223_846_793_005 &+ 1
                bytes[index] = UInt8(truncatingIfNeeded: seed >> 32)
            }
        } else {
            context.setFillColor(CGColor(srgbRed: 0.2, green: 0.4, blue: 0.6, alpha: 1))
            context.fill(CGRect(x: 0, y: 0, width: width, height: height))
        }
        let image = try #require(context.makeImage())
        let url = directory.appendingPathComponent("tagged.jpg")
        let tags: [CFString: Any] = [
            kCGImagePropertyOrientation: orientation,
            kCGImagePropertyExifDictionary: [
                kCGImagePropertyExifUserComment: comment ?? marker,
                kCGImagePropertyExifPixelXDimension: width,
                kCGImagePropertyExifPixelYDimension: height,
            ],
            kCGImagePropertyGPSDictionary: [kCGImagePropertyGPSLatitude: 40.4, kCGImagePropertyGPSLatitudeRef: "N"],
        ]
        try Images.write(image, to: url, format: .jpg, quality: 1, properties: tags)
        let source = try #require(CGImageSourceCreateWithURL(url as CFURL, nil))
        let metadata = CGImageMetadataCreateMutable()
        #expect(CGImageMetadataRegisterNamespaceForPrefix(metadata, "https://metatron.test/metadata/1.0/" as CFString, "metatron" as CFString, nil))
        #expect(CGImageMetadataSetValueWithPath(metadata, nil, "metatron:AuditMarker" as CFString, marker as CFString))
        #expect(CGImageMetadataSetValueWithPath(metadata, nil, "tiff:ImageWidth" as CFString, width as CFNumber))
        #expect(CGImageMetadataSetValueWithPath(metadata, nil, "tiff:ImageLength" as CFString, height as CFNumber))
        let tagged = directory.appendingPathComponent("with-xmp.jpg")
        let destination = try #require(CGImageDestinationCreateWithURL(tagged as CFURL, "public.jpeg" as CFString, 1, nil))
        let options: [CFString: Any] = [kCGImageDestinationMetadata: metadata, kCGImageDestinationMergeMetadata: true]
        try #require(CGImageDestinationCopyImageSource(destination, source, options as CFDictionary, nil))
        try FileManager.default.removeItem(at: url)
        try FileManager.default.moveItem(at: tagged, to: url)
        return url
    }

    private func properties(_ url: URL) throws -> [CFString: Any] {
        let source = try #require(CGImageSourceCreateWithURL(url as CFURL, nil))
        return try #require(CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any])
    }

    private func xmpMarker(_ url: URL) throws -> String? {
        try xmpValue(url, path: "metatron:AuditMarker")
    }

    private func xmpValue(_ url: URL, path: String) throws -> String? {
        let source = try #require(CGImageSourceCreateWithURL(url as CFURL, nil))
        guard let metadata = CGImageSourceCopyMetadataAtIndex(source, 0, nil) else { return nil }
        return CGImageMetadataCopyStringValueWithPath(metadata, nil, path as CFString) as String?
    }

    private func exif(_ properties: [CFString: Any]) -> [CFString: Any] {
        properties[kCGImagePropertyExifDictionary] as? [CFString: Any] ?? [:]
    }
}
