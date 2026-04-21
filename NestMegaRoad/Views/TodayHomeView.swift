import SwiftUI

struct TodayHomeView: View {
    @EnvironmentObject private var appViewModel: AppViewModel

    var body: some View {
        if let sessionID = appViewModel.todayJourneySessionID,
           let session = appViewModel.sessions.first(where: { $0.id == sessionID }),
           let path = appViewModel.paths.first(where: { $0.id == session.pathID }) {
            if session.status == .completed {
                TodayJourneyCompletedView(path: path, session: session)
            } else {
                TodayJourneyActiveView(path: path, session: session)
            }
        } else if appViewModel.shouldShowTodayEmpty {
            TodayEmptyView()
        } else {
            TodayDashboardView()
        }
    }
}
