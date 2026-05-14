import Foundation
import Observation

enum Motion: String, CaseIterable {
    case blink   // 깜빡임 (5~10s)
    case tilt    // 갸웃 (10~15s)
    case nod     // 끄덕임 (20~40s)
    case yawn    // 하품 (50~90s)

    /// 다음 발화까지 무작위 대기 시간 (초)
    func nextInterval() -> TimeInterval {
        switch self {
        case .blink: return TimeInterval.random(in: 5...10)
        case .tilt:  return TimeInterval.random(in: 10...15)
        case .nod:   return TimeInterval.random(in: 20...40)
        case .yawn:  return TimeInterval.random(in: 50...90)
        }
    }
}

/// 현재 실행 중인 모션 + 단일 포즈 슬롯을 관리.
/// CharacterView가 이 객체를 observe하여 트랜스폼/포즈를 결정한다.
@Observable
final class MotionScheduler {
    /// 활성 트랜스폼 모션 (동시 발화 가능 — 다른 종류는 합성됨)
    var activeTilt: Bool = false
    var activeNod: Bool = false

    /// 단일 포즈 슬롯 (blink/yawn은 이 슬롯을 두고 경합)
    enum Pose { case base, eyesClosed, mouthOpen }
    var pose: Pose = .base

    private var tasks: [Motion: Task<Void, Never>] = [:]

    func start() {
        for motion in Motion.allCases {
            schedule(motion)
        }
    }

    func stop() {
        tasks.values.forEach { $0.cancel() }
        tasks.removeAll()
    }

    private func schedule(_ motion: Motion) {
        tasks[motion]?.cancel()
        tasks[motion] = Task { @MainActor in
            while !Task.isCancelled {
                let wait = motion.nextInterval()
                try? await Task.sleep(for: .seconds(wait))
                if Task.isCancelled { break }
                await perform(motion)
            }
        }
    }

    @MainActor
    private func perform(_ motion: Motion) async {
        switch motion {
        case .blink:
            guard pose == .base else { return } // 다른 포즈 진행 중이면 skip
            pose = .eyesClosed
            try? await Task.sleep(for: .milliseconds(200))
            pose = .base

        case .yawn:
            guard pose == .base else { return }
            pose = .mouthOpen
            try? await Task.sleep(for: .milliseconds(1200))
            pose = .base

        case .tilt:
            guard !activeTilt else { return }
            activeTilt = true
            try? await Task.sleep(for: .seconds(1))
            activeTilt = false

        case .nod:
            guard !activeNod else { return }
            activeNod = true
            try? await Task.sleep(for: .milliseconds(800))
            activeNod = false
        }
    }
}
