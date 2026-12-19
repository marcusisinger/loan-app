struct CategorySymbols {
    static func randomName() -> String {
        if let random = symbolNames.randomElement() {
            return random
        } else {
            return ""
        }
    }
    
    static func randomNames(_ number: Int) -> [String] {
        var names: [String] = []
        for _ in 0..<number {
            names.append(randomName())
        }
        return names
    }
    
    static var symbolNames: [String] = [
        "house.fill",
        "house.lodge",
        "house.and.flag",
        "building.fill",
        "building.2.fill",
        "creditcard.fill",
        "car.fill",
        "bolt.car.fill",
        "car.2.fill",
        "bus.fill",
        "sailboat.fill",
        "macbook.and.iphone",
        "macpro.gen1",
        "macpro.gen2",
        "macpro.gen3",
        "airplane",
        "handbag",
        "bathtub.fill",
        "shower.fill",
        "fireplace.fill",
        "cooktop.fill",
        "oven.fill",
        "dishwasher.fill",
        "dryer.fill",
        "washer.fill",
        "toilet.fill",
        "bed.double.fill",
        "film.fill",
        "movieclapper.fill",
        "guitars.fill"
    ]
}
