import QtQuick
import QtQuick.Layouts
import qs.services

// Month calendar for the dashboard. ‹ › or scroll to change month; click the title
// (or "Today") to jump back. Weeks start on the locale's first day (Sunday for en_US
// and zh_TW). Always six rows, so the dashboard doesn't change height between months.
ColumnLayout {
    id: cal
    property date today: new Date()                    // the dashboard passes its clock
    property int year: today.getFullYear()
    property int month: today.getMonth()               // 0..11
    readonly property bool showingToday: year === today.getFullYear() && month === today.getMonth()
    readonly property int firstDay: Qt.locale().firstDayOfWeek % 7   // 0 = Sunday
    // Cells before the 1st that belong to the previous month.
    readonly property int lead: (new Date(year, month, 1).getDay() - firstDay + 7) % 7

    function reset() { year = today.getFullYear(); month = today.getMonth(); }
    function step(n) {
        const d = new Date(year, month + n, 1);
        year = d.getFullYear();
        month = d.getMonth();
    }

    spacing: 6

    // Scroll anywhere on the calendar to change month. Touchpads send many small deltas:
    // add them up and step once per notch (120).
    property real wheelAcc: 0
    WheelHandler {
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: e => {
            cal.wheelAcc += e.angleDelta.y;
            if (Math.abs(cal.wheelAcc) >= 120) {
                cal.step(cal.wheelAcc > 0 ? -1 : 1);
                cal.wheelAcc = 0;
            }
        }
    }

    // ── Header: month · today · ‹ › ──
    RowLayout {
        Layout.fillWidth: true
        spacing: 6
        Label {
            text: Qt.formatDate(new Date(cal.year, cal.month, 1), "MMMM yyyy")
            font.weight: Font.DemiBold
            MouseArea { anchors.fill: parent; onClicked: cal.reset() }
        }
        Rectangle { // back to this month
            visible: !cal.showingToday
            implicitWidth: todayLabel.implicitWidth + 14
            implicitHeight: 18
            radius: 9
            color: todayMouse.containsMouse ? Qt.rgba(1, 0.675, 0.196, 0.24) : Qt.rgba(1, 0.675, 0.196, 0.14)
            Label { id: todayLabel; anchors.centerIn: parent; text: "Today"; color: Theme.amber; font.pixelSize: 9 }
            MouseArea { id: todayMouse; anchors.fill: parent; hoverEnabled: true; onClicked: cal.reset() }
        }
        Item { Layout.fillWidth: true }
        Repeater {
            model: [{ icon: "chevron_left", step: -1 }, { icon: "chevron_right", step: 1 }]
            delegate: Rectangle {
                required property var modelData
                implicitWidth: 24; implicitHeight: 24; radius: 12
                color: navMouse.containsMouse ? Qt.rgba(1, 1, 1, 0.10) : "transparent"
                Icon { anchors.centerIn: parent; size: 18; text: modelData.icon; color: Theme.muted }
                MouseArea { id: navMouse; anchors.fill: parent; hoverEnabled: true; onClicked: cal.step(modelData.step) }
            }
        }
    }

    // ── Weekday names ──
    RowLayout {
        Layout.fillWidth: true
        spacing: 0
        Repeater {
            model: 7
            delegate: Label {
                required property int index
                Layout.fillWidth: true
                Layout.preferredWidth: 1                   // equal columns
                horizontalAlignment: Text.AlignHCenter
                text: Qt.locale().dayName((cal.firstDay + index) % 7, Locale.NarrowFormat)
                color: Theme.faint
                font.pixelSize: 9
            }
        }
    }

    // ── Days ──
    GridLayout {
        Layout.fillWidth: true
        columns: 7
        rowSpacing: 2
        columnSpacing: 0
        Repeater {
            model: 42
            delegate: Item {
                id: day
                required property int index
                readonly property date date: new Date(cal.year, cal.month, 1 - cal.lead + index)
                readonly property bool inMonth: date.getMonth() === cal.month
                readonly property bool isToday: date.getFullYear() === cal.today.getFullYear()
                    && date.getMonth() === cal.today.getMonth() && date.getDate() === cal.today.getDate()
                readonly property bool weekend: date.getDay() === 0 || date.getDay() === 6
                Layout.fillWidth: true
                Layout.preferredWidth: 1
                implicitHeight: 24
                Rectangle {
                    anchors.centerIn: parent
                    width: 24; height: 24; radius: 12
                    color: day.isToday ? Theme.amber : "transparent"
                }
                Label {
                    anchors.centerIn: parent
                    text: day.date.getDate()
                    font.pixelSize: Theme.textSm
                    font.weight: day.isToday ? Font.DemiBold : Font.Normal
                    color: day.isToday ? Theme.base
                         : !day.inMonth ? Theme.faint
                         : day.weekend ? Theme.muted : Theme.fg
                    opacity: day.inMonth || day.isToday ? 1 : 0.6
                }
            }
        }
    }
}
