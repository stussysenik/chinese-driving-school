import Foundation
import CoreML
import NaturalLanguage

@Observable
final class Translator {
    private let tagger = NLTagger(tagSchemes: [.language])
    private var cache: [String: String] = [:]
    private let model = Translator.loadCoreMLModel()
    
    func translate(_ text: String, to target: String = "en") -> String {
        guard target != "cs" else { return text }
        let cacheKey = "\(target)|\(text)"
        if let cached = cache[cacheKey] { return cached }
        
        let result = coreMLTranslate(text, to: target) ?? fallbackTranslate(text, to: target)
        cache[cacheKey] = result
        return result
    }
    
    private func fallbackTranslate(_ text: String, to target: String) -> String {
        let dict = target == "zh-Hans" ? chineseDictionary : englishDictionary
        return dict
            .sorted { $0.key.count > $1.key.count }
            .reduce(text) { partial, pair in
                partial.replacingOccurrences(of: pair.key, with: pair.value)
            }
    }

    private func coreMLTranslate(_ text: String, to target: String) -> String? {
        guard let model else { return nil }
        let inputKeys = model.modelDescription.inputDescriptionsByName.keys
        guard inputKeys.contains("sourceText") || inputKeys.contains("text") else { return nil }

        var values: [String: MLFeatureValue] = [:]
        if inputKeys.contains("sourceText") {
            values["sourceText"] = MLFeatureValue(string: text)
        }
        if inputKeys.contains("text") {
            values["text"] = MLFeatureValue(string: text)
        }
        if inputKeys.contains("targetLanguage") {
            values["targetLanguage"] = MLFeatureValue(string: target)
        }

        guard let provider = try? MLDictionaryFeatureProvider(dictionary: values),
              let result = try? model.prediction(from: provider) else {
            return nil
        }

        for outputKey in ["translatedText", "targetText", "output"] {
            if let value = result.featureValue(for: outputKey)?.stringValue, !value.isEmpty {
                return value
            }
        }

        return nil
    }

    private static func loadCoreMLModel() -> MLModel? {
        for name in ["CzechChineseTranslator", "TranslationModel"] {
            if let url = Bundle.main.url(forResource: name, withExtension: "mlmodelc"),
               let model = try? MLModel(contentsOf: url) {
                return model
            }
        }
        return nil
    }

    private let englishDictionary: [String: String] = [
            "Pravidla provozu": "Traffic Rules",
            "Bezpečnost jízdy": "Driving Safety",
            "Základní údržba": "Basic Maintenance",
            "Lékařská připravenost": "Medical Fitness",
            "Dopravní značky": "Traffic Signs",
            "Pravidla přednosti": "Right of Way",
            "Rychlost a vzdálenosti": "Speed and Distance",
            "Bezpečné brzdění": "Safe Braking",
            "Jízda v zimě": "Winter Driving",
            "Ovládání vozidla": "Vehicle Control",
            "Kontrola pneumatik": "Tire Check",
            "Hladiny kapalin": "Fluid Levels",
            "První pomoc": "First Aid",
            "Léky a řízení": "Medication and Driving",
            "Co znamená tato dopravní značka?": "What does this traffic sign mean?",
            "Jaká je maximální povolená rychlost v obci?": "What is the maximum speed limit in town?",
            "Kdo má přednost na kruhovém objezdu?": "Who has the right of way at a roundabout?",
            "Jaká je minimální hloubka vzorku pneumatiky v létě?": "What is the minimum tire tread depth in summer?",
            "Co dělat při ztrátě traction na ledě?": "What should you do when you lose traction on ice?",
            "Zákaz vjezdu": "No entry",
            "Zákaz stání": "No parking",
            "Přikázaný směr": "Mandatory direction",
            "Konec zákazu": "End of restriction",
            "Vozidlo na kruháči": "Vehicle already in the roundabout",
            "Vozidlo vjíždějící": "Entering vehicle",
            "Autobus": "Bus",
            "Hasičské auto": "Fire engine",
            "Sešlápnout brzdu": "Press the brake",
            "Sešlápnout plyn": "Press the accelerator",
            "Nebojovat s volantem": "Do not fight the steering wheel",
            "Zařadit neutrál": "Shift to neutral",
            "Červený kruh s bílou vodorovnou čarou znamená zákaz vjezdu.": "A red circle with a horizontal white line means no entry.",
            "V obci je maximální povolená rychlost 50 km/h.": "In town the maximum permitted speed is 50 km/h.",
            "Na kruhovém objezdu má přednost vozidlo již jedoucí na kruhovém objezdu.": "Vehicles already inside the roundabout have priority.",
            "Minimální hloubka vzorku pneumatiky v létě je 1.6 mm.": "The minimum summer tire tread depth is 1.6 mm.",
            "Při smyku na ledě je nejlepší uvolnit pedály a nenáhle nezatáčet.": "On ice, ease off the pedals and avoid sudden steering."
        ]

    private let chineseDictionary: [String: String] = [
            "Pravidla provozu": "交通规则",
            "Bezpečnost jízdy": "驾驶安全",
            "Základní údržba": "基础保养",
            "Lékařská připravenost": "医疗与急救",
            "Dopravní značky": "交通标志",
            "Pravidla přednosti": "让行规则",
            "Rychlost a vzdálenosti": "速度与车距",
            "Bezpečné brzdění": "安全制动",
            "Jízda v zimě": "冬季驾驶",
            "Ovládání vozidla": "车辆操控",
            "Kontrola pneumatik": "轮胎检查",
            "Hladiny kapalin": "液体液位",
            "První pomoc": "急救",
            "Léky a řízení": "药物与驾驶",
            "Co znamená tato dopravní značka?": "这个交通标志是什么意思？",
            "Jaká je maximální povolená rychlost v obci?": "在城镇内最高限速是多少？",
            "Kdo má přednost na kruhovém objezdu?": "在环岛上谁有优先权？",
            "Jaká je minimální hloubka vzorku pneumatiky v létě?": "夏季轮胎最小花纹深度是多少？",
            "Co dělat při ztrátě traction na ledě?": "在冰面上失去抓地力时应该怎么做？",
            "Zákaz vjezdu": "禁止驶入",
            "Zákaz stání": "禁止停车",
            "Přikázaný směr": "规定方向",
            "Konec zákazu": "限制结束",
            "Vozidlo na kruháči": "已在环岛内的车辆",
            "Vozidlo vjíždějící": "正要驶入的车辆",
            "Autobus": "公交车",
            "Hasičské auto": "消防车",
            "Sešlápnout brzdu": "踩刹车",
            "Sešlápnout plyn": "踩油门",
            "Nebojovat s volantem": "不要和方向盘较劲",
            "Zařadit neutrál": "挂空挡",
            "Červený kruh s bílou vodorovnou čarou znamená zákaz vjezdu.": "红色圆圈加白色横杠表示禁止驶入。",
            "V obci je maximální povolená rychlost 50 km/h.": "在城镇内最高限速为 50 公里/小时。",
            "Na kruhovém objezdu má přednost vozidlo již jedoucí na kruhovém objezdu.": "环岛内已经行驶的车辆享有优先权。",
            "Minimální hloubka vzorku pneumatiky v létě je 1.6 mm.": "夏季轮胎最小花纹深度为 1.6 毫米。",
            "Při smyku na ledě je nejlepší uvolnit pedály a nenáhle nezatáčet.": "在冰面打滑时，应松开踏板并避免突然转向。"
        ]
    
    func detectLanguage(_ text: String) -> String {
        tagger.string = text
        return tagger.dominantLanguage?.rawValue ?? "cs"
    }
}
