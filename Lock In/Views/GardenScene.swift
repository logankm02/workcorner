import SpriteKit
import SwiftUI

/// SpriteKit scene for the isometric garden background
class GardenScene: SKScene {
    private let theme: GardenTheme
    private let gardenManager: GardenManager
    private var totalMinutes: Int
    private var plantNodes: [SKSpriteNode] = []
    private var decorationNodes: [SKSpriteNode] = []

    // Library-specific: background node for texture swapping
    private var backgroundNode: SKSpriteNode?
    private var currentLibraryIndex: Int = 0  // Track current image index for efficiency

    init(size: CGSize, theme: GardenTheme, gardenManager: GardenManager, totalMinutes: Int) {
        self.theme = theme
        self.gardenManager = gardenManager
        self.totalMinutes = totalMinutes
        super.init(size: size)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func didMove(to view: SKView) {
        // Set scale mode for aspect fill
        scaleMode = .aspectFill
        backgroundColor = .clear

        // Initialize library index if using progression config
        if let config = theme.progressionConfig {
            currentLibraryIndex = config.imageIndex(totalMinutes: totalMinutes)
        }

        setupBackground()
        setupGarden()
    }

    /// Setup the background image
    private func setupBackground() {
        let background = SKSpriteNode(imageNamed: theme.backgroundImageName)
        background.position = CGPoint(x: size.width / 2, y: size.height / 2)
        background.size = size
        background.zPosition = -1000
        background.texture?.filteringMode = .nearest // Pixel-perfect rendering
        background.name = "background"
        addChild(background)

        // Store reference for library theme (for texture swapping)
        if theme.style == .library {
            backgroundNode = background
        }
    }

    /// Setup plants and decorations based on unlocked items
    private func setupGarden() {
        // Branch based on garden style
        switch theme.style {
        case .nature:
            setupNatureGarden()
        case .library:
            setupLibraryGarden()
        }
    }

    /// NATURE MECHANIC: Spawning - flowers/bushes appear at coordinates
    private func setupNatureGarden() {
        // Clear existing nodes
        plantNodes.forEach { $0.removeFromParent() }
        decorationNodes.forEach { $0.removeFromParent() }
        plantNodes.removeAll()
        decorationNodes.removeAll()

        // Add plants
        let plantsToShow = min(gardenManager.plantsUnlocked, theme.plantableCoordinates.count)

        for i in 0..<plantsToShow {
            let coordinate = theme.plantableCoordinates[i]
            let stage = gardenManager.getPlantStage(index: i, totalMinutes: totalMinutes)
            addPlant(at: coordinate, stage: stage)
        }

        // Add decorations (benches, bushes, etc.) at intervals
        let decorationsToShow = min(gardenManager.decorationsUnlocked, max(0, theme.plantableCoordinates.count - plantsToShow))

        for i in 0..<decorationsToShow {
            let coordinateIndex = plantsToShow + i
            if coordinateIndex < theme.plantableCoordinates.count {
                let coordinate = theme.plantableCoordinates[coordinateIndex]
                addDecoration(at: coordinate, index: i)
            }
        }
    }

    /// LIBRARY MECHANIC: Evolution - background texture changes based on time intervals
    private func setupLibraryGarden() {
        guard let config = theme.progressionConfig, let background = backgroundNode else { return }

        // Calculate current image index based on total minutes
        let newIndex = config.imageIndex(totalMinutes: totalMinutes)

        // Only update texture if index changed (efficiency optimization)
        if newIndex != currentLibraryIndex {
            currentLibraryIndex = newIndex
            let imageName = config.images[newIndex]

            // Update background texture to show library progress
            let newTexture = SKTexture(imageNamed: imageName)
            newTexture.filteringMode = .nearest // Pixel-perfect
            background.texture = newTexture
        }
    }

    /// Add a plant node at a specific position with a specific growth stage
    private func addPlant(at position: CGPoint, stage: Int) {
        let imageName = "flower_stage_\(stage)"
        let plant = SKSpriteNode(imageNamed: imageName)
        plant.position = position
        plant.texture?.filteringMode = .nearest // Pixel-perfect

        // Isometric depth sorting: nodes lower on screen appear in front
        plant.zPosition = -position.y

        // Add subtle idle animation
        let float = SKAction.sequence([
            SKAction.moveBy(x: 0, y: 3, duration: 2.0),
            SKAction.moveBy(x: 0, y: -3, duration: 2.0)
        ])
        plant.run(SKAction.repeatForever(float))

        addChild(plant)
        plantNodes.append(plant)
    }

    /// Add a decoration node at a specific position
    private func addDecoration(at position: CGPoint, index: Int = 0) {
        // Alternate between bench and bush decorations
        let decorationTypes = ["decor_bench", "decor_bush"]
        let imageName = decorationTypes[index % decorationTypes.count]

        let decoration = SKSpriteNode(imageNamed: imageName)
        decoration.position = position
        decoration.texture?.filteringMode = .nearest

        // Isometric depth sorting
        decoration.zPosition = -position.y

        addChild(decoration)
        decorationNodes.append(decoration)
    }

    /// Update garden when time changes
    func updateGarden(totalMinutes: Int) {
        let previousMinutes = self.totalMinutes
        self.totalMinutes = totalMinutes

        gardenManager.updateUnlockedItems(totalMinutes: totalMinutes)

        // Branch based on garden style
        switch theme.style {
        case .nature:
            updateNatureGarden(previousMinutes: previousMinutes)
        case .library:
            updateLibraryGarden(previousMinutes: previousMinutes)
        }
    }

    /// Update nature garden: spawning mechanic with animations
    private func updateNatureGarden(previousMinutes: Int) {
        // Check if we need to add new plants
        if gardenManager.shouldShowUnlockAnimation(previousMinutes: previousMinutes, currentMinutes: totalMinutes) {
            // New plant unlocked! Show animation
            setupGarden()
            if let lastPlant = plantNodes.last {
                showUnlockAnimation(for: lastPlant)
            }
        } else {
            // Just update existing plants to show growth
            setupGarden()
        }
    }

    /// Update library garden: evolution mechanic with interval-based transitions
    private func updateLibraryGarden(previousMinutes: Int) {
        guard let config = theme.progressionConfig else { return }

        let previousIndex = config.imageIndex(totalMinutes: previousMinutes)
        let currentIndex = config.imageIndex(totalMinutes: totalMinutes)

        // Check if we've progressed to a new image
        if currentIndex > previousIndex {
            // Image changed! Show transition animation
            setupGarden() // Update background texture (with efficiency check inside)

            if let background = backgroundNode {
                // Fade transition effect
                background.alpha = 0
                let fadeIn = SKAction.fadeIn(withDuration: 0.8)
                background.run(fadeIn)

                // Add sparkle effect at center to celebrate progress
                let centerPosition = CGPoint(x: size.width / 2, y: size.height / 2)
                addSparkleEffect(at: centerPosition)
            }
        } else {
            // No progress yet, just ensure correct texture (efficiency check inside)
            setupGarden()
        }
    }

    /// Show unlock animation for a newly unlocked item
    private func showUnlockAnimation(for node: SKSpriteNode) {
        // Start small and scale up
        node.setScale(0.1)
        node.alpha = 0

        let scaleUp = SKAction.scale(to: 1.0, duration: 0.5)
        scaleUp.timingMode = .easeOut

        let fadeIn = SKAction.fadeIn(withDuration: 0.5)

        let group = SKAction.group([scaleUp, fadeIn])
        node.run(group)

        // Add sparkle effect
        addSparkleEffect(at: node.position)
    }

    /// Add sparkle particle effect
    private func addSparkleEffect(at position: CGPoint) {
        // Create simple circle sparkles instead of requiring texture
        for _ in 0..<20 {
            let sparkle = SKShapeNode(circleOfRadius: 3)
            sparkle.fillColor = .cyan
            sparkle.strokeColor = .white
            sparkle.lineWidth = 1
            sparkle.position = position
            sparkle.zPosition = 1000

            // Random direction and speed
            let angle = CGFloat.random(in: 0...(2 * .pi))
            let speed = CGFloat.random(in: 30...80)
            let dx = cos(angle) * speed
            let dy = sin(angle) * speed

            // Animate outward and fade
            let move = SKAction.moveBy(x: dx, y: dy, duration: 1.0)
            let fadeOut = SKAction.fadeOut(withDuration: 1.0)
            let scale = SKAction.scale(to: 0.1, duration: 1.0)
            let group = SKAction.group([move, fadeOut, scale])
            let remove = SKAction.removeFromParent()

            sparkle.run(SKAction.sequence([group, remove]))
            addChild(sparkle)
        }
    }
}
