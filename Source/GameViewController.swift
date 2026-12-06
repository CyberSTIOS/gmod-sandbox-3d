import UIKit
import SceneKit

final class GameViewController: UIViewController {
    private var sceneView: SCNView!
    private var scene: SCNScene!
    private var cameraNode: SCNNode!

    override func viewDidLoad() {
        super.viewDidLoad()
        setupScene()
        setupCamera()
        setupWorld()
        setupGestures()
    }

    private func setupScene() {
        sceneView = SCNView(frame: view.bounds)
        sceneView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        sceneView.backgroundColor = UIColor(red: 0.12, green: 0.14, blue: 0.18, alpha: 1.0)
        sceneView.allowsCameraControl = false
        sceneView.antialiasingMode = .multisampling4X
        view.addSubview(sceneView)

        scene = SCNScene()
        scene.physicsWorld.gravity = SCNVector3(0, -9.8, 0)
        sceneView.scene = scene

        let ambientLight = SCNNode()
        ambientLight.light = SCNLight()
        ambientLight.light?.type = .ambient
        ambientLight.light?.intensity = 400
        scene.rootNode.addChildNode(ambientLight)

        let dirLight = SCNNode()
        dirLight.light = SCNLight()
        dirLight.light?.type = .directional
        dirLight.light?.intensity = 900
        dirLight.light?.castsShadow = true
        dirLight.eulerAngles = SCNVector3(-Float.pi / 3, Float.pi / 4, 0)
        scene.rootNode.addChildNode(dirLight)
    }

    private func setupCamera() {
        cameraNode = SCNNode()
        cameraNode.camera = SCNCamera()
        cameraNode.camera?.zNear = 0.05
        cameraNode.camera?.zFar = 200
        cameraNode.position = SCNVector3(0, 2.0, 8.0)
        scene.rootNode.addChildNode(cameraNode)
        sceneView.pointOfView = cameraNode
    }

    private func setupWorld() {
        let floorGeo = SCNBox(width: 40, height: 1, length: 40, chamferRadius: 0)
        let floorMat = SCNMaterial()
        floorMat.diffuse.contents = UIColor.darkGray
        floorGeo.materials = [floorMat]

        let floorNode = SCNNode(geometry: floorGeo)
        floorNode.position = SCNVector3(0, -0.5, 0)
        floorNode.physicsBody = SCNPhysicsBody(type: .static, shape: nil)
        scene.rootNode.addChildNode(floorNode)

        spawnProp(at: SCNVector3(0, 1.0, 0), size: 1.0, color: .systemOrange)
        spawnProp(at: SCNVector3(1.5, 2.2, -1.0), size: 0.8, color: .systemTeal)
        spawnProp(at: SCNVector3(-1.2, 3.0, -0.5), size: 1.2, color: .systemRed)
    }

    private func spawnProp(at position: SCNVector3, size: CGFloat, color: UIColor) {
        let box = SCNBox(width: size, height: size, length: size, chamferRadius: 0.03)
        let mat = SCNMaterial()
        mat.diffuse.contents = color
        box.materials = [mat]

        let node = SCNNode(geometry: box)
        node.position = position
        node.physicsBody = SCNPhysicsBody(type: .dynamic, shape: nil)
        node.physicsBody?.mass = 1.5
        scene.rootNode.addChildNode(node)
    }

    private func setupGestures() {
        let tap = UITapGestureRecognizer(target: self, action: #selector(handleTap(_:)))
        sceneView.addGestureRecognizer(tap)

        let pan = UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
        sceneView.addGestureRecognizer(pan)
    }

    @objc private func handleTap(_ gesture: UITapGestureRecognizer) {
        let location = gesture.location(in: sceneView)
        let hitResults = sceneView.hitTest(location, options: nil)
        if let hit = hitResults.first, let body = hit.node.physicsBody, body.type == .dynamic {
            let impulse = SCNVector3(0, 5.0, -3.0)
            body.applyForce(impulse, asImpulse: true)
        } else {
            let forward = cameraNode.presentation.worldFront
            let spawnPos = SCNVector3(
                cameraNode.position.x + forward.x * 4.0,
                cameraNode.position.y + forward.y * 4.0 + 1.0,
                cameraNode.position.z + forward.z * 4.0
            )
            let colors: [UIColor] = [.systemBlue, .systemGreen, .systemYellow, .systemPurple, .systemPink]
            spawnProp(at: spawnPos, size: 0.9, color: colors.randomElement() ?? .systemBlue)
        }
    }

    @objc private func handlePan(_ gesture: UIPanGestureRecognizer) {
        let translation = gesture.translation(in: sceneView)
        cameraNode.eulerAngles.y -= Float(translation.x) * 0.005
        cameraNode.eulerAngles.x = max(
            -Float.pi / 2.2,
            min(Float.pi / 2.2, cameraNode.eulerAngles.x - Float(translation.y) * 0.005)
        )
        gesture.setTranslation(.zero, in: sceneView)
    }

    override var prefersStatusBarHidden: Bool {
        true
    }
}
