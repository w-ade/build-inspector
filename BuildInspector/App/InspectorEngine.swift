import Foundation
import Combine

/// The state machine driving Inspector Mode.
///
/// This owns:
/// - whether Inspector Mode is ON/OFF
/// - the currently displayed `ProjectNode` (if any)
/// - dispatch between mock mode and real Finder hover monitoring
///
/// The UI layer (menu bar, panel, settings, debug window) only ever talks
/// to this object.
@MainActor
final class InspectorEngine: ObservableObject {
    @Published var isInspectorModeOn: Bool = false {
        didSet { handleModeChange() }
    }
    @Published var currentNode: ProjectNode?
    @Published var lastEvidence: [String] = []
    @Published var lastRawHoverPath: String?
    @Published var isMockMode: Bool = false
    @Published var showConfidence: Bool = true
    @Published var hoverDelayMillis: Double = 450

    let projectRootStore = ProjectRootStore()
    let permissionManager = PermissionManager()

    private var hoverMonitor: AccessibilityHoverMonitor?
    private var panelController: ExplanationPanelController?

    init() {
        panelController = ExplanationPanelController()
    }

    private func handleModeChange() {
        if isInspectorModeOn {
            start()
        } else {
            stop()
        }
    }

    private func start() {
        guard !isMockMode else { return }
        permissionManager.refreshStatus()
        guard permissionManager.isTrusted else {
            // Do not silently fail — surface the permission requirement.
            isInspectorModeOn = false
            return
        }
        let monitor = AccessibilityHoverMonitor(hoverDelay: hoverDelayMillis / 1000.0) { [weak self] path in
            self?.handleHover(path: path)
        } onHoverEnd: { [weak self] in
            self?.handleHoverEnd()
        }
        monitor.start()
        hoverMonitor = monitor
    }

    private func stop() {
        hoverMonitor?.stop()
        hoverMonitor = nil
        panelController?.hide()
        currentNode = nil
    }

    private func handleHover(path: String) {
        lastRawHoverPath = path
        if let cached = AnalysisCache.shared.node(for: path) {
            present(cached)
            return
        }
        guard let node = RoleClassifier.classify(path: path, projectRoots: projectRootStore.roots) else {
            currentNode = nil
            panelController?.hide()
            return
        }
        AnalysisCache.shared.store(node)
        present(node)
    }

    private func present(_ node: ProjectNode) {
        currentNode = node
        lastEvidence = node.evidence
        panelController?.show(node: node, showConfidence: showConfidence)
    }

    private func handleHoverEnd() {
        currentNode = nil
        panelController?.hide()
    }

    /// Used by Mock Mode to simulate a hover without real Finder AX access.
    func simulateHover(path: String) {
        handleHover(path: path)
    }

    func simulateHoverEnd() {
        handleHoverEnd()
    }
}
