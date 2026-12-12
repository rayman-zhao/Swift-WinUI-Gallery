import ControlsModule
import Foundation
import RsFoundation
import RsUI
import UWP
import Win2D
import WinAppSDK
import WinUI
import WindowsFoundation

/// ContentIsland 的示例，对应上游 Samples/ContentIsland/ContentIslandPage.xaml 和 SampleSupport 下的 HelmetScenario、
/// SceneNodeCommon：每点一次 Load model，旋转的损坏头盔场景就装进下一张卡片，场景在它自己的内容岛里。
/// 上游的卡片靠 CommunityToolkit 的 WrapPanel 换行，这里是 VariableSizedWrapGrid。
enum ContentIslandSample {
    static func examples(_ context: WindowContext) -> [ControlExample] {
        [
            ControlExample(
                header: tr("A basic content island with content."),
                xaml: cardXAML,
                swift: """
                    let root = try XamlReader.load(xaml) as! Grid
                    let rectanglePanel = try root.findName("RectanglePanel") as! VariableSizedWrapGrid
                    let rectangles = rectanglePanel.children.compactMap { $0 as? Rectangle }
                    var nextHostElementIndex = 0
                    var islandEntries: [IslandEntry] = []

                    // Upstream's LoadModel: the helmet scene goes onto a card, in a content island of its own
                    let loadModel = { (rect: Rectangle) async throws in
                        let parentIsland = rect.xamlRoot!.contentIsland!
                        let placementVisual = try ElementCompositionPreview.getElementVisual(rect) as! ContainerVisual
                        let size = rect.actualSize

                        // The ChildSiteLink must live as long as the visual connection between parent and child islands
                        let childSiteLink = try ChildSiteLink.create(parentIsland, placementVisual)

                        // Keep the link's offset within the parent island in step with the card's, for UIA
                        let layoutUpdated = rect.layoutUpdated.addHandler { sender, _ in
                            // Called for every XAML layout change on this thread: keep it cheap
                            guard let rectangle = sender as? Rectangle else { return }
                            try? syncOffset(of: rectangle, to: childSiteLink)
                        }
                        try syncOffset(of: rect, to: childSiteLink)

                        placementVisual.size = size
                        childSiteLink.actualSize = size

                        // Track the entry before loading, so unloading the page during the load still disposes of it
                        let entry = IslandEntry(rect: rect, link: childSiteLink, layoutUpdated: layoutUpdated)
                        islandEntries.append(entry)

                        // The ContentIsland is connected to the ChildSiteLink and must outlive this method
                        let helmetIsland = try await HelmetScenario.createIsland(placementVisual.compositor)
                        if !childSiteLink.isClosed {
                            entry.island = helmetIsland
                            try childSiteLink.connect(helmetIsland)
                        } else {
                            // The page was unloaded while the island was loading: release it immediately
                            try? helmetIsland.close()
                        }
                    }

                    let loadModelButton = try root.findName("LoadModel") as! Button
                    loadModelButton.click.addHandler { _, _ in
                        guard nextHostElementIndex < rectangles.count else { return }
                        let rect = rectangles[nextHostElementIndex]
                        nextHostElementIndex += 1

                        Task {
                            do {
                                try await loadModel(rect)
                            } catch {
                                log.error("ContentIsland: loading the helmet model failed: \\(error)")
                            }
                        }
                    }

                    root.unloaded.addHandler { _, _ in
                        for entry in islandEntries {
                            entry.dispose()
                        }
                        islandEntries.removeAll()
                        nextHostElementIndex = 0
                    }

                    // IslandEntry keeps a card's link, island and LayoutUpdated handler together until the page is
                    // unloaded; HelmetScenario builds the rotating helmet scene (both are in this sample's source).
                    """,
                wire: { root in
                    let rectanglePanel = try root.findName("RectanglePanel") as! VariableSizedWrapGrid
                    let rectangles = rectanglePanel.children.compactMap { $0 as? Rectangle }
                    var nextHostElementIndex = 0
                    var islandEntries: [IslandEntry] = []

                    let loadModel = { (rect: Rectangle) async throws in
                        let parentIsland = rect.xamlRoot!.contentIsland!
                        let placementVisual = try ElementCompositionPreview.getElementVisual(rect) as! WinAppSDK.ContainerVisual
                        let size = rect.actualSize

                        let childSiteLink: WinAppSDK.ChildSiteLink! = try WinAppSDK.ChildSiteLink.create(parentIsland, placementVisual)

                        // 让链接在父岛里的偏移跟上卡片的，UIA 才对得上
                        let layoutUpdated = rect.layoutUpdated.addHandler { sender, _ in
                            guard let rectangle = sender as? Rectangle else { return }
                            try? syncOffset(of: rectangle, to: childSiteLink)
                        }
                        try syncOffset(of: rect, to: childSiteLink)

                        placementVisual.size = size
                        childSiteLink.actualSize = size

                        let entry = IslandEntry(rect: rect, link: childSiteLink, layoutUpdated: layoutUpdated)
                        islandEntries.append(entry)

                        let helmetIsland = try await HelmetScenario.createIsland(placementVisual.compositor)
                        if !childSiteLink.isClosed {
                            entry.island = helmetIsland
                            try childSiteLink.connect(helmetIsland)
                        } else {
                            try? helmetIsland.close()
                        }
                    }

                    let loadModelButton = try root.findName("LoadModel") as! Button
                    loadModelButton.click.addHandler { _, _ in
                        guard nextHostElementIndex < rectangles.count else { return }
                        let rect = rectangles[nextHostElementIndex]
                        nextHostElementIndex += 1

                        Task {
                            do {
                                try await loadModel(rect)
                            } catch {
                                log.error("ContentIsland: loading the helmet model failed: \(error)")
                            }
                        }
                    }

                    root.unloaded.addHandler { _, _ in
                        for entry in islandEntries {
                            entry.dispose()
                        }
                        islandEntries.removeAll()
                        nextHostElementIndex = 0
                    }
                })
        ]
    }

    /// 一张卡片上装好的内容岛，对应上游的 IslandEntry。
    final class IslandEntry {
        init(rect: Rectangle, link: WinAppSDK.ChildSiteLink, layoutUpdated: EventCleanup) {
            self.rect = rect
            self.link = link
            self.layoutUpdated = layoutUpdated
        }

        let rect: Rectangle
        // The ChildSiteLink must live as long as the visual connection between parent and child islands
        let link: WinAppSDK.ChildSiteLink
        let layoutUpdated: EventCleanup
        var island: WinAppSDK.ContentIsland?

        func dispose() {
            layoutUpdated.dispose()
            try? link.close()
            try? island?.close()
        }
    }

    /// Matrix4x4.CreateTranslation 的等价物：投影只给了逐字段的矩阵。
    static func translationMatrix(x: Float, y: Float) -> Matrix4x4 {
        var matrix = Matrix4x4()
        matrix.m11 = 1
        matrix.m22 = 1
        matrix.m33 = 1
        matrix.m44 = 1
        matrix.m41 = x
        matrix.m42 = y
        return matrix
    }

    /// 上游的 layoutUpdatedEventHandler：让链接在父岛里的偏移跟上卡片的，UIA 才对得上。
    private static func syncOffset(of rectangle: Rectangle, to childSiteLink: WinAppSDK.ChildSiteLink) throws {
        guard let transform = try rectangle.transformToVisual(nil) else { return }
        let point = try transform.transformPoint(Point(x: 0, y: 0))
        childSiteLink.localToParentTransformMatrix = translationMatrix(x: point.x, y: point.y)
    }

    // 上游 SampleSupport/SampleHelpers/SceneNode 下的 HelmetScenario.cs 和 SceneNodeCommon.cs。
    // 工厂方法返回的是隐式解包可选值，存进局部常量要标明类型，否则摊平成可选。
    private enum HelmetScenario {
        static func createIsland(_ compositor: WinAppSDK.Compositor) async throws -> WinAppSDK.ContentIsland {
            // The visual's lifetime is managed by the ContentIsland and compositor, not this method.
            let visual = try await loadDamagedHelmet(compositor)
            return try WinAppSDK.ContentIsland.create(visual)
        }

        private static func loadDamagedHelmet(_ compositor: WinAppSDK.Compositor) async throws -> SceneVisual {
            // Initialize Win2D, used for loading bitmaps. The CanvasDevice and CompositionGraphicsDevice
            // lifetimes are tied to the composition surfaces they create, which outlive this method.
            let canvasDevice = CanvasDevice()
            let graphicsDevice: CompositionGraphicsDevice! = try CanvasComposition.createCompositionGraphicsDevice(compositor, canvasDevice)

            // Create the Visuals and SceneNode structure, along with default rotation animations.
            let sceneVisual: SceneVisual! = try SceneVisual.create(compositor)
            sceneVisual.relativeOffsetAdjustment = Vector3(x: 0.5, y: 0.5, z: 0)

            let worldNode: SceneNode! = try SceneNode.create(compositor)
            sceneVisual.root = worldNode

            let rotateAngleAnimation: WinAppSDK.ScalarKeyFrameAnimation! = try compositor.createScalarKeyFrameAnimation()
            try rotateAngleAnimation.insertKeyFrame(0, 0)
            try rotateAngleAnimation.insertKeyFrame(0.5, 360)
            try rotateAngleAnimation.insertKeyFrame(1, 0)
            rotateAngleAnimation.duration = TimeSpan(duration: 15 * 10_000_000)
            rotateAngleAnimation.iterationBehavior = .forever
            worldNode.transform.rotationAxis = Vector3(x: 0, y: 1, z: 0)
            try worldNode.transform.startAnimation("RotationAngleInDegrees", rotateAngleAnimation)

            let sceneNode0: SceneNode! = try SceneNode.create(compositor)
            sceneNode0.transform.scale = Vector3(x: 170, y: 170, z: 170)
            sceneNode0.transform.orientation = Quaternion(x: 0.70710683, y: 0, z: 0, w: 0.70710683)
            worldNode.children.append(sceneNode0)

            let sceneNodeForTheGLTFMesh0: SceneNode! = try SceneNode.create(compositor)
            sceneNode0.children.append(sceneNodeForTheGLTFMesh0)

            // Load all file data in parallel. Scene graph objects prefer the UI thread, but Win2D can load
            // and create the bitmaps on background threads. The files ship in the app's resource bundle.
            let meshPaths = (6...9).map { App.context.resourceBundle.path(forResource: "DamagedHelmet\($0)", ofType: "bin")! }
            let bitmapPaths = (1...5).map { App.context.resourceBundle.path(forResource: "DamagedHelmet\($0)", ofType: "bmp")! }
            async let vertexData = loadMemoryBuffer(from: URL(fileURLWithPath: meshPaths[0]))
            async let normalData = loadMemoryBuffer(from: URL(fileURLWithPath: meshPaths[1]))
            async let texCoordData = loadMemoryBuffer(from: URL(fileURLWithPath: meshPaths[2]))
            async let indexData = loadMemoryBuffer(from: URL(fileURLWithPath: meshPaths[3]))
            async let canvasBitmap0 = loadCanvasBitmap(canvasDevice, bitmapPaths[0])
            async let canvasBitmap1 = loadCanvasBitmap(canvasDevice, bitmapPaths[1])
            async let canvasBitmap2 = loadCanvasBitmap(canvasDevice, bitmapPaths[2])
            async let canvasBitmap3 = loadCanvasBitmap(canvasDevice, bitmapPaths[3])
            async let canvasBitmap4 = loadCanvasBitmap(canvasDevice, bitmapPaths[4])
            let (vertex, normal, texCoord, index, bitmap0, bitmap1, bitmap2, bitmap3, bitmap4) =
                try await (vertexData, normalData, texCoordData, indexData, canvasBitmap0, canvasBitmap1, canvasBitmap2, canvasBitmap3, canvasBitmap4)

            // Generate mipmaps from the bitmaps, which are needed for 3D rendering.
            let materialInput0 = try loadMipmap(graphicsDevice, from: bitmap0)
            let materialInput1 = try loadMipmap(graphicsDevice, from: bitmap1)
            let materialInput2 = try loadMipmap(graphicsDevice, from: bitmap2)
            let materialInput3 = try loadMipmap(graphicsDevice, from: bitmap3)
            let materialInput4 = try loadMipmap(graphicsDevice, from: bitmap4)

            // Copy loaded binary data into mesh: verticies, normals, ...
            let mesh0: SceneMesh! = try SceneMesh.create(compositor)
            mesh0.primitiveTopology = .triangleList
            try mesh0.fillMeshAttribute(.vertex, .r32g32b32Float, vertex)
            try mesh0.fillMeshAttribute(.normal, .r32g32b32Float, normal)
            try mesh0.fillMeshAttribute(.texCoord0, .r32g32Float, texCoord)
            try mesh0.fillMeshAttribute(.index, .r16uInt, index)

            // Initialize the material with different texture inputs (color, roughness, normals, ...)
            let sceneMaterial0: SceneMetallicRoughnessMaterial! = try SceneMetallicRoughnessMaterial.create(compositor)

            let renderComponent0: SceneMeshRendererComponent! = try SceneMeshRendererComponent.create(compositor)
            renderComponent0.mesh = mesh0
            renderComponent0.material = sceneMaterial0
            sceneNodeForTheGLTFMesh0.components.append(renderComponent0)

            sceneMaterial0.baseColorFactor = Vector4(x: 1, y: 1, z: 1, w: 1)
            sceneMaterial0.baseColorInput = try createMaterial(compositor, materialInput0, for: renderComponent0, "BaseColorInput")
            sceneMaterial0.roughnessFactor = 1
            sceneMaterial0.metallicFactor = 1
            sceneMaterial0.metallicRoughnessInput = try createMaterial(compositor, materialInput1, for: renderComponent0, "MetallicRoughnessInput")
            sceneMaterial0.normalScale = 1
            sceneMaterial0.normalInput = try createMaterial(compositor, materialInput2, for: renderComponent0, "NormalInput")
            sceneMaterial0.occlusionStrength = 1
            sceneMaterial0.occlusionInput = try createMaterial(compositor, materialInput3, for: renderComponent0, "OcclusionInput")
            sceneMaterial0.alphaMode = .opaque
            sceneMaterial0.isDoubleSided = false
            sceneMaterial0.emissiveFactor = Vector3(x: 1, y: 1, z: 1)
            sceneMaterial0.emissiveInput = try createMaterial(compositor, materialInput4, for: renderComponent0, "EmissiveInput")

            return sceneVisual
        }

        /// 上游 SceneNodeCommon.LoadMipmapFromBitmap：把贴图画进合成贴图链的每一级。
        private static func loadMipmap(
            _ graphicsDevice: CompositionGraphicsDevice, from canvasBitmap: CanvasBitmap
        ) throws -> CompositionMipmapSurface {
            let size = SizeInt32(width: 2048, height: 2048)
            let mipmapSurface: CompositionMipmapSurface! =
                try graphicsDevice.createMipmapSurface(size, .b8g8r8a8uIntNormalized, .premultiplied)

            var drawDestRect = Rect(x: 0, y: 0, width: 2048, height: 2048)
            let drawSourceRect = Rect(x: 0, y: 0, width: 2048, height: 2048)
            for level in 0..<mipmapSurface.levelCount {
                // Draw the image to the surface
                let drawingSurface: CompositionDrawingSurface! = try mipmapSurface.getDrawingSurfaceForLevel(level)
                let session: CanvasDrawingSession! = try CanvasComposition.createDrawingSession(drawingSurface)
                defer { try? session.close() }
                try session.clear(Color(a: 0, r: 0, g: 0, b: 0))
                try session.drawImage(canvasBitmap, drawDestRect, drawSourceRect)

                drawDestRect = Rect(x: 0, y: 0, width: drawDestRect.width / 2, height: drawDestRect.height / 2)
            }

            return mipmapSurface
        }

        /// 上游 SceneNodeCommon.CreateMaterial。
        private static func createMaterial(
            _ compositor: WinAppSDK.Compositor, _ mipmap: CompositionMipmapSurface, for rendererComponent: SceneMeshRendererComponent,
            _ mapping: String
        ) throws -> SceneSurfaceMaterialInput {
            let materialInput: SceneSurfaceMaterialInput! = try SceneSurfaceMaterialInput.create(compositor)
            materialInput.surface = mipmap
            materialInput.bitmapInterpolationMode = .magLinearMinLinearMipLinear
            materialInput.wrappingUMode = .repeat
            materialInput.wrappingVMode = .repeat
            _ = rendererComponent.uvMappings.insert(mapping, .texCoord0)
            return materialInput
        }

        /// 上游 SceneNodeCommon.LoadMemoryBufferFromUriAsync。文件读进 Data 后拷进 MemoryBuffer。
        nonisolated private static func loadMemoryBuffer(from url: URL) async throws -> MemoryBuffer {
            let data = try Data(contentsOf: url)
            let memoryBuffer = MemoryBuffer(UInt32(data.count))
            let reference: AnyIMemoryBufferReference! = try memoryBuffer.createReference()
            if let bytes = try reference.buffer {
                _ = data.copyBytes(to: bytes)
            }
            return memoryBuffer
        }

        /// 上游 SceneNodeCommon.LoadIntoCanvasBitmap：打包时用 ms-appx 的 Uri 重载，未打包时把文件路径交给字符串重载。
        /// Uri 重载不收 file: 地址（报“仅支持 http、https、ms-appx 和 ms-appdata”），资源包的路径两种运行方式都读得到。
        nonisolated private static func loadCanvasBitmap(_ canvasDevice: CanvasDevice, _ fileName: String) async throws -> CanvasBitmap {
            try await CanvasBitmap.loadAsync(canvasDevice, fileName).get()!
        }
    }

    // 上游用 x:Key 样式给六张卡片定尺寸；这里直接写成隐式样式。每张卡片连同边距占 416，正好是下方网格的单元。
    private static let cardXAML = """
        <Grid RowDefinitions="Auto,Auto,*" RowSpacing="8">
            <Grid.Resources>
                <Style TargetType="Rectangle">
                    <Setter Property="Stroke" Value="{ThemeResource CardStrokeColorDefaultBrush}"/>
                    <Setter Property="StrokeThickness" Value="1"/>
                    <Setter Property="Width" Value="400"/>
                    <Setter Property="Height" Value="400"/>
                    <Setter Property="Fill" Value="{ThemeResource CardBackgroundFillColorDefaultBrush}"/>
                    <Setter Property="RadiusX" Value="8"/>
                    <Setter Property="RadiusY" Value="8"/>
                    <Setter Property="Margin" Value="8"/>
                </Style>
            </Grid.Resources>
            <TextBlock Text="Here's an ContentIsland in a ScrollViewer. Notice now the content scrolls and clips correctly."
                       TextWrapping="Wrap"/>
            <Button Name="LoadModel" Grid.Row="1" Content="Load model" Style="{StaticResource AccentButtonStyle}"/>
            <VariableSizedWrapGrid Name="RectanglePanel" Grid.Row="2" Orientation="Horizontal" ItemWidth="416" ItemHeight="416"
                                   HorizontalAlignment="Left">
                <Rectangle/>
                <Rectangle/>
                <Rectangle/>
                <Rectangle/>
                <Rectangle/>
                <Rectangle/>
            </VariableSizedWrapGrid>
        </Grid>
        """
}
