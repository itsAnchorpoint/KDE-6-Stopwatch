import QtQuick 2.15
import QtQuick.Controls 2.15 as QQC2
import QtQuick.Dialogs
import QtQuick.Layouts 1.15
import org.kde.kirigami 2.20 as Kirigami
import org.kde.plasma.core 2.1 as PlasmaCore
import org.kde.plasma.components 3.0 as PlasmaComponents3
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    property string cfg_stoppedColor
    property string cfg_runningColor
    property string cfg_pausedColor
    property int cfg_borderRadius
    property int cfg_fontSize
    property string cfg_fontFamily
    property int cfg_fontWeight
    property int cfg_height
    
    property string cfg_addIntervals
    property string cfg_subtractIntervals
    
    property string cfg_stoppedColorDefault
    property string cfg_runningColorDefault
    property string cfg_pausedColorDefault
    property int cfg_borderRadiusDefault
    property int cfg_fontSizeDefault
    property string cfg_fontFamilyDefault
    property int cfg_heightDefault
    property string cfg_addIntervalsDefault
    property string cfg_subtractIntervalsDefault
    
    function colorToString(color) {
        if (typeof color === "string") return color
        return color.toString()
    }
    
    function stringToColor(str) {
        if (!str || str === "") return Qt.color("#9ca3af")
        try {
            return Qt.color(str)
        } catch (e) {
            return Qt.color("#9ca3af")
        }
    }
    
    Kirigami.FormLayout {
        id: form
        
        Item {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: i18n("Colors")
        }
        
        RowLayout {
            Kirigami.FormData.label: i18n("Stopped color:")
            
            Rectangle {
                width: Kirigami.Units.gridUnit * 2
                height: Kirigami.Units.gridUnit * 1.5
                color: stringToColor(cfg_stoppedColor || "#9ca3af")
                border.width: 1
                border.color: Kirigami.Theme.textColor
                radius: 2
                
                MouseArea {
                    anchors.fill: parent
                    onClicked: stoppedColorDialog.open()
                }
            }
            
            PlasmaComponents3.Label {
                text: cfg_stoppedColor || "#9ca3af"
                Layout.minimumWidth: Kirigami.Units.gridUnit * 6
            }
        }
        
        RowLayout {
            Kirigami.FormData.label: i18n("Running color:")
            
            Rectangle {
                width: Kirigami.Units.gridUnit * 2
                height: Kirigami.Units.gridUnit * 1.5
                color: stringToColor(cfg_runningColor || "#4ade80")
                border.width: 1
                border.color: Kirigami.Theme.textColor
                radius: 2
                
                MouseArea {
                    anchors.fill: parent
                    onClicked: runningColorDialog.open()
                }
            }
            
            PlasmaComponents3.Label {
                text: cfg_runningColor || "#4ade80"
                Layout.minimumWidth: Kirigami.Units.gridUnit * 6
            }
        }
        
        RowLayout {
            Kirigami.FormData.label: i18n("Paused color:")
            
            Rectangle {
                width: Kirigami.Units.gridUnit * 2
                height: Kirigami.Units.gridUnit * 1.5
                color: stringToColor(cfg_pausedColor || "#facc15")
                border.width: 1
                border.color: Kirigami.Theme.textColor
                radius: 2
                
                MouseArea {
                    anchors.fill: parent
                    onClicked: pausedColorDialog.open()
                }
            }
            
            PlasmaComponents3.Label {
                text: cfg_pausedColor || "#facc15"
                Layout.minimumWidth: Kirigami.Units.gridUnit * 6
            }
        }
        
        Item {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: i18n("Appearance")
        }
        
        QQC2.SpinBox {
            id: borderRadiusSpinBox
            Kirigami.FormData.label: i18n("Border radius:")
            from: 0
            to: 100
            value: cfg_borderRadius || 4
            onValueModified: cfg_borderRadius = value
        }
        
        QQC2.SpinBox {
            id: fontSizeSpinBox
            Kirigami.FormData.label: i18n("Font size:")
            from: 8
            to: 72
            value: cfg_fontSize || Kirigami.Theme.defaultFont.pixelSize
            onValueModified: cfg_fontSize = value
        }
        
        RowLayout {
            Kirigami.FormData.label: i18n("Font family:")
            
            QQC2.ComboBox {
                id: fontFamilyCombo
                model: Qt.fontFamilies()
                editable: true
                currentIndex: model.indexOf(cfg_fontFamily || Kirigami.Theme.defaultFont.family)
                onActivated: index => {
                    cfg_fontFamily = model[index]
                }
                onAccepted: {
                    cfg_fontFamily = editText
                }
            }
        }
        
        QQC2.ComboBox {
            id: fontWeightCombo
            Kirigami.FormData.label: i18n("Font weight:")
            
            property var weightModel: [
                { text: i18n("Thin"), value: Font.Thin },
                { text: i18n("Light"), value: Font.Light },
                { text: i18n("Normal"), value: Font.Normal },
                { text: i18n("Medium"), value: Font.Medium },
                { text: i18n("Demi Bold"), value: Font.DemiBold },
                { text: i18n("Bold"), value: Font.Bold },
                { text: i18n("Extra Bold"), value: Font.ExtraBold },
                { text: i18n("Black"), value: Font.Black }
            ]
            
            model: weightModel.map(item => item.text)
            
            Component.onCompleted: {
                var weight = cfg_fontWeight || Font.Normal
                for (var i = 0; i < weightModel.length; i++) {
                    if (weightModel[i].value === weight) {
                        currentIndex = i
                        break
                    }
                }
            }
            
            onActivated: index => {
                cfg_fontWeight = weightModel[index].value
            }
        }
        
        QQC2.SpinBox {
            id: heightSpinBox
            Kirigami.FormData.label: i18n("Height:")
            from: 0
            to: 200
            value: cfg_height || 0
            onValueModified: cfg_height = value
        }
    }
    
    ColorDialog {
        id: stoppedColorDialog
        title: i18n("Select stopped color")
        selectedColor: stringToColor(cfg_stoppedColor || "#9ca3af")
        onAccepted: {
            cfg_stoppedColor = selectedColor.toString()
        }
    }
    
    ColorDialog {
        id: runningColorDialog
        title: i18n("Select running color")
        selectedColor: stringToColor(cfg_runningColor || "#4ade80")
        onAccepted: {
            cfg_runningColor = selectedColor.toString()
        }
    }
    
    ColorDialog {
        id: pausedColorDialog
        title: i18n("Select paused color")
        selectedColor: stringToColor(cfg_pausedColor || "#facc15")
        onAccepted: {
            cfg_pausedColor = selectedColor.toString()
        }
    }
}
