import SwiftUI

struct HelpView: View {
    @ObservedObject var selection: HelpSelection
    @ObservedObject private var settings = SettingsStore.shared

    private var book: HelpBook? { HelpCatalog.book(for: settings.language) }
    private var filtered: [HelpArticle] { book?.articles.filter { $0.matches(selection.query) } ?? [] }

    var body: some View {
        if let book {
            NavigationSplitView {
                VStack(spacing: 0) {
                    TextField(L("Search help"), text: $selection.query)
                        .textFieldStyle(.roundedBorder)
                        .accessibilityLabel(L("Search help"))
                        .padding(12)
                    List(selection: Binding<String?>(get: { selection.destination.articleID }, set: { id in
                        if let id { selection.destination = HelpDestination(id) }
                    })) {
                        ForEach(book.groups) { group in
                            let articles = filtered.filter { $0.group == group.id }
                            if !articles.isEmpty {
                                Section(group.title) {
                                    ForEach(articles) { article in
                                        Text(article.title).tag(article.id)
                                    }
                                }
                            }
                        }
                    }.listStyle(.sidebar)
                    if filtered.isEmpty {
                        Text(L("No topics found. Try a file format, a button label or a symptom."))
                            .font(.callout).foregroundStyle(.secondary).padding()
                    }
                }.navigationSplitViewColumnWidth(min: 240, ideal: 275, max: 340)
            } detail: {
                if let article = book.article(selection.destination.articleID) {
                    HelpArticleView(article: article, book: book, destination: selection.destination)
                        .id(book.language + article.id)
                        .environment(\.openURL, OpenURLAction { url in
                            if let destination = HelpDestination(url: url), book.contains(destination) {
                                selection.navigate(destination, in: book)
                                return .handled
                            }
                            return url.scheme == "https" ? .systemAction : .discarded
                        })
                }
            }
            .tint(settings.interfaceAccent)
            .navigationTitle(book.title)
            .onChange(of: settings.language) { _, _ in
                HelpWindowController.shared.window?.title = self.book?.title ?? L("METATRON Help")
            }
        } else {
            ContentUnavailableView(L("Help is unavailable"), systemImage: "questionmark.circle",
                                   description: Text(L("The help files are missing. Reinstall the complete METATRON application.")))
        }
    }
}

private struct HelpArticleView: View {
    let article: HelpArticle
    let book: HelpBook
    let destination: HelpDestination

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 24) {
                    VStack(alignment: .leading, spacing: 12) {
                        Text(article.title).font(.largeTitle.bold()).accessibilityAddTraits(.isHeader)
                        markdown(article.summary).font(.title3).foregroundStyle(.secondary)
                        if article.id == "start" { markdown(book.notice).font(.callout) }
                        if article.id == "start" || article.id == "convert" {
                            Button(L("Save demo CSV…"), systemImage: "square.and.arrow.down") { HelpDemo.saveCSV() }
                                .buttonStyle(.bordered)
                        }
                    }.id("top")
                    ForEach(article.sections) { section in
                        VStack(alignment: .leading, spacing: 12) {
                            Text(section.title).font(.title2.weight(.semibold)).accessibilityAddTraits(.isHeader)
                            if let body = section.body { markdown(body) }
                            if let steps = section.steps {
                                ForEach(Array(steps.enumerated()), id: \.offset) { index, text in
                                    HStack(alignment: .top, spacing: 10) {
                                        Text("\(index + 1).").monospacedDigit().foregroundStyle(.secondary).frame(minWidth: 24, alignment: .trailing)
                                        markdown(text).frame(maxWidth: .infinity, alignment: .leading)
                                    }.accessibilityElement(children: .combine)
                                }
                            }
                            if let bullets = section.bullets {
                                ForEach(Array(bullets.enumerated()), id: \.offset) { _, text in
                                    HStack(alignment: .top, spacing: 10) {
                                        Text("•").foregroundStyle(.secondary)
                                        markdown(text).frame(maxWidth: .infinity, alignment: .leading)
                                    }
                                }
                            }
                        }.id(section.id)
                    }
                }
                .textSelection(.enabled)
                .lineSpacing(4)
                .padding(30)
                .frame(maxWidth: 850, alignment: .leading)
                .frame(maxWidth: .infinity, alignment: .center)
            }
            .task(id: destination) {
                await Task.yield()
                scroll(proxy)
            }
        }
    }
    private func scroll(_ proxy: ScrollViewProxy) {
        proxy.scrollTo(destination.anchor ?? "top", anchor: .top)
    }
    private func markdown(_ text: String) -> Text {
        Text((try? AttributedString(markdown: text, options: .init(interpretedSyntax: .inlineOnlyPreservingWhitespace))) ?? AttributedString(text))
    }
}
