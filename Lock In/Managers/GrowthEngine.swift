import Foundation

/// Deterministic growth engine that maps walking minutes to discrete garden stages
///
/// NOTE: Currently used for milestone tracking. Growth stages are calculated
/// but not visually displayed yet. The visual garden feature will be added later.
struct GrowthEngine {

    // MARK: - Growth Constants

    /// Minutes required to reach each growth stage
    enum GrowthMilestones {
        static let seed: Int = 0          // Starting state
        static let sprout: Int = 5        // 5 minutes
        static let youngPlant: Int = 15   // 15 minutes
        static let mature: Int = 30       // 30 minutes
        static let bloom: Int = 60        // 1 hour
        static let flourish: Int = 120    // 2 hours
    }

    // MARK: - Growth Stages

    enum GrowthStage: String, Codable, CaseIterable {
        case empty
        case seed
        case sprout
        case youngPlant
        case mature
        case bloom
        case flourish

        var displayName: String {
            switch self {
            case .empty: return "empty soil"
            case .seed: return "seed"
            case .sprout: return "sprout"
            case .youngPlant: return "young plant"
            case .mature: return "mature plant"
            case .bloom: return "blooming"
            case .flourish: return "flourishing"
            }
        }

        var minutesRequired: Int {
            switch self {
            case .empty: return 0
            case .seed: return GrowthMilestones.seed
            case .sprout: return GrowthMilestones.sprout
            case .youngPlant: return GrowthMilestones.youngPlant
            case .mature: return GrowthMilestones.mature
            case .bloom: return GrowthMilestones.bloom
            case .flourish: return GrowthMilestones.flourish
            }
        }
    }

    // MARK: - Pure Growth Function

    /// Maps total walking minutes to the current growth stage
    /// This is a pure function - same input always produces same output
    static func calculateStage(totalMinutes: Int) -> GrowthStage {
        switch totalMinutes {
        case 0..<GrowthMilestones.seed:
            return .empty
        case GrowthMilestones.seed..<GrowthMilestones.sprout:
            return .seed
        case GrowthMilestones.sprout..<GrowthMilestones.youngPlant:
            return .sprout
        case GrowthMilestones.youngPlant..<GrowthMilestones.mature:
            return .youngPlant
        case GrowthMilestones.mature..<GrowthMilestones.bloom:
            return .mature
        case GrowthMilestones.bloom..<GrowthMilestones.flourish:
            return .bloom
        default:
            return .flourish
        }
    }

    /// Returns the next stage and minutes needed to reach it
    static func nextStageInfo(currentMinutes: Int) -> (stage: GrowthStage, minutesNeeded: Int)? {
        let currentStage = calculateStage(totalMinutes: currentMinutes)

        guard let currentIndex = GrowthStage.allCases.firstIndex(of: currentStage),
              currentIndex < GrowthStage.allCases.count - 1 else {
            return nil // Already at max stage
        }

        let nextStage = GrowthStage.allCases[currentIndex + 1]
        let minutesNeeded = nextStage.minutesRequired - currentMinutes

        return (nextStage, minutesNeeded)
    }

    /// Returns progress percentage to next stage (0.0 to 1.0)
    static func progressToNextStage(currentMinutes: Int) -> Double {
        let currentStage = calculateStage(totalMinutes: currentMinutes)

        guard let nextInfo = nextStageInfo(currentMinutes: currentMinutes) else {
            return 1.0 // Already at max
        }

        let currentStageMinutes = currentStage.minutesRequired
        let nextStageMinutes = nextInfo.stage.minutesRequired
        let rangeSize = nextStageMinutes - currentStageMinutes
        let progress = currentMinutes - currentStageMinutes

        return Double(progress) / Double(rangeSize)
    }
}
