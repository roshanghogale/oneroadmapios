import Foundation
import Combine
import SwiftUI

class CarouselTimerManager: ObservableObject {
    @Published var currentIndex = 0
    private var timer: Timer?
    private let itemCount = 4

    func start() {
        print("Starting carousel timer...")
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 3.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            let nextIndex = (self.currentIndex + 1) % self.itemCount
            print("Timer fired, updating index to \(nextIndex)")
            if nextIndex == 0 {
                withAnimation {
                    self.currentIndex = 0
                }
            } else {
                withAnimation(.easeInOut(duration: 0.5)) {
                    self.currentIndex = nextIndex
                }
            }
        }
        timer?.fire()
    }

    func stop() {
        print("Stopping carousel timer...")
        timer?.invalidate()
        timer = nil
    }

    func setIndex(_ index: Int) {
        print("Setting index to \(index)")
        withAnimation(.easeInOut(duration: 0.5)) {
            self.currentIndex = index % itemCount
        }
    }
}
