import SwiftUI
import WidgetKit

// MOB-P6-012: lock-screen shortcuts, "Add expense" and "Add income". Each side
// is its own widget (one tap target each); the person adds the one they need.
// There is no home-screen size on purpose: it costs space and cannot show the
// app icon. They show no data: a tap opens freeva://record[?type=income],
// behind the app's own lock screen.

enum RecordKind {
    case expense, income

    var url: URL {
        switch self {
        case .expense: return URL(string: "freeva://record")!
        case .income: return URL(string: "freeva://record?type=income")!
        }
    }
    var title: LocalizedStringKey {
        self == .expense ? "widget.expense.title" : "widget.income.title"
    }
    var description: LocalizedStringKey {
        self == .expense ? "widget.expense.description" : "widget.income.description"
    }
    var kind: String {
        self == .expense ? "FreevaRecordExpenseWidget" : "FreevaRecordIncomeWidget"
    }
}

struct RecordEntry: TimelineEntry {
    let date: Date
}

// Nothing on the widget changes, so it never asks to be refreshed.
struct RecordProvider: TimelineProvider {
    func placeholder(in context: Context) -> RecordEntry { RecordEntry(date: Date()) }
    func getSnapshot(in context: Context, completion: @escaping (RecordEntry) -> Void) {
        completion(RecordEntry(date: Date()))
    }
    func getTimeline(in context: Context, completion: @escaping (Timeline<RecordEntry>) -> Void) {
        completion(Timeline(entries: [RecordEntry(date: Date())], policy: .never))
    }
}

/// The brand symbol drawn as a one-colour shape, so the lock screen can tint it.
private struct BrandSymbol: View {
    var body: some View {
        Image("FreevaSymbol").resizable().renderingMode(.template).scaledToFit()
    }
}

struct RecordView: View {
    let record: RecordKind
    @Environment(\.widgetFamily) private var family

    var body: some View {
        switch family {
        case .accessoryRectangular:
            HStack(spacing: 8) {
                BrandSymbol().frame(width: 26, height: 26)
                VStack(alignment: .leading, spacing: 0) {
                    Text(record.title).font(.headline).lineLimit(1)
                    Text("Freeva").font(.caption).foregroundStyle(.secondary)
                }
                Spacer(minLength: 0)
            }
            .widgetURL(record.url)
        default:
            ZStack {
                AccessoryWidgetBackground()
                BrandSymbol().padding(14)
                // − for a spend, + for money coming in.
                Image(systemName: record == .expense ? "minus.circle.fill" : "plus.circle.fill")
                    .font(.system(size: 15, weight: .bold))
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
                    .padding(4)
            }
            .widgetURL(record.url)
        }
    }
}

private struct RecordWidgetBody: View {
    let record: RecordKind

    var body: some View {
        if #available(iOS 17.0, *) {
            RecordView(record: record).containerBackground(for: .widget) { Color.clear }
        } else {
            RecordView(record: record)
        }
    }
}

struct FreevaRecordExpenseWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: RecordKind.expense.kind, provider: RecordProvider()) { _ in
            RecordWidgetBody(record: .expense)
        }
        .configurationDisplayName(RecordKind.expense.title)
        .description(RecordKind.expense.description)
        .supportedFamilies([.accessoryCircular, .accessoryRectangular])
    }
}

struct FreevaRecordIncomeWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: RecordKind.income.kind, provider: RecordProvider()) { _ in
            RecordWidgetBody(record: .income)
        }
        .configurationDisplayName(RecordKind.income.title)
        .description(RecordKind.income.description)
        .supportedFamilies([.accessoryCircular, .accessoryRectangular])
    }
}

@main
struct FreevaQuickRecordBundle: WidgetBundle {
    var body: some Widget {
        FreevaRecordExpenseWidget()
        FreevaRecordIncomeWidget()
    }
}
