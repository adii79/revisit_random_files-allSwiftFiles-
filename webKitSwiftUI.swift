import Foundation
import SwiftUI
import WebKit

print("wow its working ....")

// Displaying web content

struct ContentView: View {
var body: some View {
WebView (url: URL(string: "https://www.google.com"))
}
}



// Displaying web content 

struct ContentView1: View {
var body: some View {
WebView(
url: URL(string: "https://www.webkit.org")
)
}
}

//Updating URL dynamucally

struct ContentView2: View {
@State private var toggle = false
var body: some View {
WebView (url: toggle
? URL (string: "https://www.webkit.org")
:URL(string: "https://www.swift.org")
)
// • toolbar {
// Button (buttonName, systemImage: buttonIcon) {
// toggle.toggle()
// }
// }

// as this is written in vs code so the button and toolbar lines are commented out

}
}



// Combinig WebView and WebPage

struct ContentView3 : View {
    @State private var page = WebPage()
    var body: some View {
        NavigationStack {
            WebView(page)
            .navigationTitle(page.title)
        }
    }

}



// Loading web content 

// Loading a URL request 
let page = WebPage()
var request = URLRequest(url: item.url)
request.attribution = .user

page.load(request)

//Loading an HTML string 
// for local files
let page = WebPage()
page.load(html: item.html, baseURL: URL(string:"about:blank"))

//Loading Data 
let page = WebPage()
let base = URL(string:"about:blank")!
let mimeType = "application/x-webarchive"

page.load(item.webarchiveData, mimeType: mimeType, characterEncoding: .utf8, baseURL: base)



// import SwiftUI
// import WebKit

// struct ContentView3: View {
//     @State private var page = WebPage()

//     var body: some View {
//         NavigationStack {
//             WebView(page)
//                 .navigationTitle(page.title)
//                 .task {
//                     // load a webpage as soon as the view appears
//                     if let url = URL(string: "https://www.apple.com") {
//                         let request = URLRequest(url: url)
//                         page.load(request)
//                     }
//                 }
//         }
//     }
// }



// Loading an article

@Observable
final class ArticleViewModel {
    var page: WebPage
    var lake : LakeArticle

    init(lake: LakeArticle) {
        self.lake = lake 
        self.page = WebPage()
    }
    func loadArticle() {
        page.load(URLRequest(url: lake.url))
    }

}


// eg..
struct LakeArticle {
    var title: String
    var url: URL
    var summary: String
}


// Displaying an article

struct ArtivleView: View {
    @Environment(ArticleViewModel.self) private var model

    var body: some View {
        WebView(model.page)
        .onAppear {
            model.loadArticle()
        }
        .ignoresSafeArea(.all, edges: .bottom)
    }
}

//// working model of all above code 
 import SwiftUI
import WebKit 

struct LakeArticle {
    let title: String
    let url: URL
}

@Observable
final class ArticleViewModel {
    var page: WebPage
    var lake: LakeArticle

    init(lake: LakeArticle) {
        self.lake = lake
        self.page = WebPage()
    }

    func loadArticle() {
        page.load(URLRequest(url: lake.url))
    }
}

struct ArticleView: View {
    @Environment(ArticleViewModel.self) private var model

    var body: some View {
        WebView(model.page)
            .onAppear {
                model.loadArticle()
            }
            .ignoresSafeArea(.all, edges: .bottom)
    }
}

#Preview {
    // 👇 create your own article
    let myArticle = LakeArticle(
        title: "Apple Developer",
        url: URL(string: "https://developer.apple.com")!
    )
    
    // 👇 pass it into the model and environment
    ArticleView()
        .environment(ArticleViewModel(lake: myArticle))
}




//Creating a custom scheme handler

// struct LakeResourceSchemeHandler: URLSchemeHandler {
//     func reply(
//         for request: URLRequest
//     ) -> some AsyncSequence<URLSchemeTaskResult, any Error> {
//         AsyncThrowingStream { continuation in 
//         let resourceData = dataForLake(request.url, bundle: .main)
//         let response = responseForLake(request.url, contentLength: resourceData.count)
        
//         continuation.yield(.response(response))
//         continuation.yield(.data(resourceData))
//         continuation.finish()
//         }
//     }
// }


struct LakeResourceSchemeHandler: URLSchemeHandler {
    func reply(
        for request: URLRequest
    ) -> some AsyncSequence<URLSchemeTaskResult, any Error> {
        AsyncThrowingStream { continuation in 
        Task {
            let response = await getResponse()
            continuation.yield(.response(response))

            for await dataChunk in getDataStream() {
                continuation.yield(.data(dataChunk))
            }

        }
        continuation.finish()
        }
    }
}


// use above code like this 
let page = WebPage()
page.registerURLSchemeHandler(LakeResourceSchemeHandler(), forScheme: "lake")
page.load(URLRequest(url: URL(string: "lake://index.html")!))



// Registering the lakes:// custom scheme
init(lake: LakeArticle) {
self.lake = lake
let scheme = URLScheme("lakes")!
let handler = LakeResourceSchemeHandler()
var configuration = WebPage.Configuration()
configuration.urlSchemeHandlers[scheme] = handler
self.page = WebPage(configuration: configuration)
}


let url = URL(string: "lakes://introduction")!
page.load(url)


// Providing default articles
import Foundation

struct LakeArticle: Identifiable {
    let id = UUID()
    let name: String
    let url: URL
}

extension LakeArticle {
    static let defaults = [
        LakeArticle(
            name: "Lake Tahoe",
            url: URL(string: "lakes://tahoe.html")!
        ),
        LakeArticle(
            name: "Lake Ontario",
            url: URL(string: "lakes://ontario.html")!
        ),
        LakeArticle(
            name: "Lake Superior",
            url: URL(string: "lakes://superior.html")!
        )
    ]
}



// Getting the current navigation event
let page = WebPage ()
guard let event = page.currentNavigationEvent else {
return
}
let navigationID = event.navigationID
switch event.kind {... }



func loadArticle() async {
    let id = page.load(URLRequest(url: lake.url))
    let events = Observations { page.currentNavigationEvent }

    for await event in events where event?.navigationID == id {
        switch event?.kind {
        case let .failed(error):
            self.currentError = error
        case .finished:
            lake.sections = await parseSections()
        default:
            break
        }
    }
}




