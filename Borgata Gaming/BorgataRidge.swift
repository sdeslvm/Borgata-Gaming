import Foundation
import SwiftUI

struct BorgataEntryScreen: View {
    @StateObject private var loader: BorgataWebLoader

    init(loader: BorgataWebLoader) {
        _loader = StateObject(wrappedValue: loader)
    }

    var body: some View {
        ZStack {
            BorgataWebViewBox(loader: loader)
                .opacity(loader.state == .finished ? 1 : 0.5)
            switch loader.state {
            case .progressing(let percent):
                BorgataProgressIndicator(value: percent)
            case .failure(let err):
                BorgataErrorIndicator(err: err)  // err теперь String
            case .noConnection:
                BorgataOfflineIndicator()
            default:
                EmptyView()
            }
        }
    }
}

private struct BorgataProgressIndicator: View {
    let value: Double
    var body: some View {
        GeometryReader { geo in
            BorgataLoadingOverlay(progress: value)
                .frame(width: geo.size.width, height: geo.size.height)
                .background(Color.black)
        }
    }
}

private struct BorgataErrorIndicator: View {
    let err: String  // было Error, стало String
    var body: some View {
        Text("Ошибка: \(err)").foregroundColor(.red)
    }
}

private struct BorgataOfflineIndicator: View {
    var body: some View {
        Text("Нет соединения").foregroundColor(.gray)
    }
}

