
import WidgetKit
import SwiftUI

struct Provider: TimelineProvider {
  func readObjects() -> [Object] {
    var objects: [Object] = []
    let archiveURL =
      FileManager.sharedContainerURL()
      .appendingPathComponent("objects.json")
    print(">>> \(archiveURL)")

    if let codeData = try? Data(contentsOf: archiveURL) {
      do {
        objects = try JSONDecoder()
          .decode([Object].self, from: codeData)
      } catch {
        print("Error: Can't decode contents")
      }
    }
    return objects
  }

  func placeholder(in context: Context) -> SimpleEntry {
    SimpleEntry(date: Date(), object: Object.sample(isPublicDomain: true))
  }

  func getSnapshot(in context: Context, completion: @escaping (SimpleEntry) -> Void) {
    let entry = SimpleEntry(date: Date(), object: Object.sample(isPublicDomain: false))
    completion(entry)
  }

  func getTimeline(in context: Context, completion: @escaping (Timeline<SimpleEntry>) -> Void) {
    var entries: [SimpleEntry] = []

    let currentDate = Date()
    let interval = 2

    let objects = readObjects()
    for index in 0 ..< objects.count {
      let entryDate = Calendar.current.date(
        byAdding: .second,
        value: index * interval,
        to: currentDate)!
      let entry = SimpleEntry(
        date: entryDate,
        object: objects[index])
      entries.append(entry)
    }

    let timeline = Timeline(entries: entries, policy: .atEnd)
    completion(timeline)
  }
}

struct SimpleEntry: TimelineEntry {
  let date: Date
  let object: Object
}

struct DetailIndicatorView: View {
  let title: String

  var body: some View {
    HStack(alignment: .firstTextBaseline) {
      Text(title)
      Spacer()
      Image(systemName: "doc.text.image.fill")
    }
  }
}

struct TheMetWidgetEntryView: View {
  var entry: Provider.Entry

  var body: some View {
    VStack {
      Text("The Met")
        .font(.headline)
      Divider()

      if !entry.object.isPublicDomain {
        WebIndicatorView(title: entry.object.title)
          .padding()
          .background(.metBackground)
          .foregroundStyle(.white)
      } else {
        DetailIndicatorView(title: entry.object.title)
          .padding()
          .background(.metForeground)
      }
    }
    .truncationMode(.middle)
    .fontWeight(.semibold)
    .widgetURL(URL(string: "themet://\(entry.object.objectID)"))
  }
}

struct TheMetWidget: Widget {
  let kind: String = "TheMetWidget"

  var body: some WidgetConfiguration {
    StaticConfiguration(kind: kind, provider: Provider()) { entry in
      if #available(iOS 17.0, *) {
        TheMetWidgetEntryView(entry: entry)
          .containerBackground(.fill.tertiary, for: .widget)
      } else {
        TheMetWidgetEntryView(entry: entry)
          .padding()
          .background()
      }
    }
    .configurationDisplayName("The Met")
    .description("View objects from the Metropolitan Museum.")
    .supportedFamilies([.systemMedium, .systemLarge])
  }
}

#Preview(as: .systemLarge) {
  TheMetWidget()
} timeline: {
  SimpleEntry(date: .now, object: Object.sample(isPublicDomain: true))
  SimpleEntry(date: .now, object: Object.sample(isPublicDomain: false))
}
