import SwiftUI
import AVKit

struct PagingReelsView: UIViewControllerRepresentable {
    @Binding var reels: [Reel]
    let viewModel: ReelsViewModel
    @Binding var currentIndex: Int

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    func makeUIViewController(context: Context) -> UIPageViewController {
        let controller = UIPageViewController(
            transitionStyle: .scroll,
            navigationOrientation: .vertical,
            options: nil
        )
        controller.dataSource = context.coordinator
        controller.delegate = context.coordinator

        if let initialVC = context.coordinator.makeReelViewController(at: currentIndex) {
            controller.setViewControllers([initialVC], direction: .forward, animated: false)
        }

        return controller
    }

    func updateUIViewController(_ uiViewController: UIPageViewController, context: Context) {
        guard let visibleVC = uiViewController.viewControllers?.first else { return }
        if visibleVC.view.tag != currentIndex {
            if let newVC = context.coordinator.makeReelViewController(at: currentIndex) {
                uiViewController.setViewControllers([newVC], direction: .forward, animated: false)
            }
        }
    }

    class Coordinator: NSObject, UIPageViewControllerDataSource, UIPageViewControllerDelegate {
        let parent: PagingReelsView
        private var cache: [Int: UIViewController] = [:]

        init(parent: PagingReelsView) {
            self.parent = parent
        }

        func makeReelViewController(at index: Int) -> UIViewController? {
            guard parent.reels.indices.contains(index) else { return nil }

            if let cached = cache[index] {
                return cached
            }

            // Fix: Create a valid Binding<Reel> using subscript
            let reelBinding = Binding<Reel>(
                get: { self.parent.reels[index] },
                set: { self.parent.reels[index] = $0 }
            )

            let vc = UIHostingController(rootView: ReelView(reel: reelBinding, viewModel: parent.viewModel))
            vc.view.tag = index
            cache[index] = vc
            return vc
        }

        func pageViewController(_ pageViewController: UIPageViewController, viewControllerBefore viewController: UIViewController) -> UIViewController? {
            let index = viewController.view.tag
            return makeReelViewController(at: index - 1)
        }

        func pageViewController(_ pageViewController: UIPageViewController, viewControllerAfter viewController: UIViewController) -> UIViewController? {
            let index = viewController.view.tag
            return makeReelViewController(at: index + 1)
        }

        func pageViewController(_ pageViewController: UIPageViewController, didFinishAnimating finished: Bool, previousViewControllers: [UIViewController], transitionCompleted completed: Bool) {
            if completed, let visibleVC = pageViewController.viewControllers?.first {
                parent.currentIndex = visibleVC.view.tag
            }
        }
    }
}


struct ShortsView: View {
    @StateObject private var viewModel = ReelsViewModel()
    @Environment(\.dismiss) private var dismiss
    @State private var currentIndex = 0

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            if viewModel.reels.indices.contains(currentIndex) {
                PagingReelsView(reels: $viewModel.reels, viewModel: viewModel, currentIndex: $currentIndex)
                    .edgesIgnoringSafeArea(.all)
            }

            VStack {
                HStack {
                    Button(action: { dismiss() }) {
                        Image(systemName: "arrow.left")
                            .foregroundColor(.black)
                            .frame(width: 35, height: 35)
                            .background(Color.white)
                            .clipShape(Circle())
                            .shadow(radius: 3)
                    }
                    .padding(.leading, 24)
                    .padding(.top, 52)
                    Spacer()
                }
                Spacer()
            }
        }
        .onAppear {
            viewModel.fetchReels()
            if let first = viewModel.reels.first {
                viewModel.visibleReelId = first.id
            }
        }
    }
}

#Preview {
    ShortsView()
}
