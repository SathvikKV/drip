import ActivityKit
import WidgetKit
import SwiftUI

struct DripIslandLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: DripIslandAttributes.self) { context in
            // Lock screen / banner view (not used much, but required)
            HStack {
                Image(systemName: "scissors.circle.fill")
                    .foregroundStyle(.white)
                Text(context.state.statusText)
                    .foregroundStyle(.white)
                    .font(.caption)
            }
            .padding()
            .background(.black)
        } dynamicIsland: { context in
            DynamicIsland {
                // Expanded (long press) — not the primary interaction
                DynamicIslandExpandedRegion(.leading) {
                    Image(systemName: "scissors.circle.fill")
                        .foregroundStyle(.white)
                        .font(.title2)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text("Tap to lasso")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    Text(context.state.statusText)
                        .font(.caption)
                        .foregroundStyle(.white)
                }
            } compactLeading: {
                Image(systemName: "scissors.circle.fill")
                    .foregroundStyle(.white)
                    .font(.caption)
            } compactTrailing: {
                Circle()
                    .fill(.white)
                    .frame(width: 8, height: 8)
            } minimal: {
                Image(systemName: "scissors.circle.fill")
                    .foregroundStyle(.white)
                    .font(.caption2)
            }
            .keylineTint(.white)
            .contentMargins(.horizontal, 10, for: .compactLeading)
        }
    }
}
