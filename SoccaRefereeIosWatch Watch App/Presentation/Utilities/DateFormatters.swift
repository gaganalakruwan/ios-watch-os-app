import Foundation

enum DateFormatters {
    private static let serverFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd HH:mm:ss"
        f.locale = Locale(identifier: "en_US_POSIX")
        return f
    }()

    private static let amPmFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "h:mm a"
        return f
    }()

    private static let monthDayYearFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "MMM d, yyyy"
        return f
    }()

    static func formatToAmPm(_ dateTime: String) -> String {
        guard let date = serverFormatter.date(from: dateTime) else { return dateTime }
        return amPmFormatter.string(from: date)
    }

    static func formatToDate(_ dateTime: String) -> String {
        guard let date = serverFormatter.date(from: dateTime) else { return dateTime }
        return monthDayYearFormatter.string(from: date)
    }
}
