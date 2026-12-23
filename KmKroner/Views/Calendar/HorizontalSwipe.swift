//
//  HorizontalSwipe.swift
//  KmKroner
//

import SwiftUI

/// A left or right swipe that leaves up and down to the scroll view.
// UIKit, because a SwiftUI DragGesture can't be limited to one direction.
struct HorizontalSwipe: UIGestureRecognizerRepresentable {
    let onSwipeLeft: () -> Void
    let onSwipeRight: () -> Void

    func makeCoordinator(converter: CoordinateSpaceConverter) -> Coordinator {
        Coordinator()
    }

    func makeUIGestureRecognizer(context: Context) -> UIPanGestureRecognizer {
        let pan = UIPanGestureRecognizer()
        pan.delegate = context.coordinator
        return pan
    }

    func handleUIGestureRecognizerAction(_ pan: UIPanGestureRecognizer, context: Context) {
        guard pan.state == .ended else { return }
        let distance = pan.translation(in: pan.view).x
        if distance > 30 {
            onSwipeRight()
        } else if distance < -30 {
            onSwipeLeft()
        }
    }

    final class Coordinator: NSObject, UIGestureRecognizerDelegate {
        /// Says no to up and down movement, so the scroll view gets the touch.
        func gestureRecognizerShouldBegin(_ recognizer: UIGestureRecognizer) -> Bool {
            guard let pan = recognizer as? UIPanGestureRecognizer else { return false }
            let speed = pan.velocity(in: pan.view)
            return abs(speed.x) > abs(speed.y)
        }
    }
}
