import Foundation

public struct RuleEngine {
    public init() {}

    public func makePlan(files: [FileItem], rules: [TidyRule]) -> TidyPlan {
        let rulesByCategory = Dictionary(uniqueKeysWithValues: rules.map { ($0.category, $0) })

        let items = files.map { file in
            if file.category == .installer {
                return TidyPlanItem(
                    file: file,
                    destinationURL: nil,
                    note: "Installer package; review before deleting manually.",
                    isMoveable: false
                )
            }

            guard let rule = rulesByCategory[file.category], rule.enabled else {
                return TidyPlanItem(
                    file: file,
                    destinationURL: nil,
                    note: "No enabled rule for this file.",
                    isMoveable: false
                )
            }

            let destination = rule.destinationURL.appendingPathComponent(file.name)
            return TidyPlanItem(
                file: file,
                destinationURL: destination,
                note: "Ready to move to \(rule.destinationURL.lastPathComponent).",
                isMoveable: true
            )
        }

        return TidyPlan(items: items)
    }
}
