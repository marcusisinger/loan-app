import SwiftUI

let languageCode = String(Locale.preferredLanguages[0].prefix(2))
let isSwedish = languageCode == "sv"
