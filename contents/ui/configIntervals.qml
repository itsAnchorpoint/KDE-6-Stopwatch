import QtQuick 2.15
import QtQuick.Controls 2.15 as QQC2
import QtQuick.Layouts 1.15
import org.kde.kirigami 2.20 as Kirigami
import org.kde.plasma.core 2.1 as PlasmaCore
import org.kde.plasma.components 3.0 as PlasmaComponents3
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    id: root
    
    property string cfg_addIntervals
    property string cfg_subtractIntervals
    
    property string cfg_stoppedColor
    property string cfg_runningColor
    property string cfg_pausedColor
    property int cfg_borderRadius
    property int cfg_fontSize
    property string cfg_fontFamily
    property int cfg_verticalPadding
    
    property string cfg_addIntervalsDefault
    property string cfg_subtractIntervalsDefault
    property string cfg_stoppedColorDefault
    property string cfg_runningColorDefault
    property string cfg_pausedColorDefault
    property int cfg_borderRadiusDefault
    property int cfg_fontSizeDefault
    property string cfg_fontFamilyDefault
    property int cfg_verticalPaddingDefault
    
    property bool _initializing: true
    
    function parseIntervalsArray(intervalString) {
        var arr = []
        if (intervalString) {
            var str = String(intervalString)
            var parts = str.split(",")
            for (var i = 0; i < parts.length; i++) {
                var val = parseInt(parts[i])
                if (!isNaN(val) && val > 0) {
                    arr.push(val)
                }
            }
        }
        if (arr.length === 0) {
            arr = [1]
        }
        return arr
    }
    
    function getAddIntervalsString() {
        return cfg_addIntervals || "300,900,1800,3600"
    }
    
    function getSubtractIntervalsString() {
        return cfg_subtractIntervals || "300,900,1800,3600"
    }
    
    function updateIntervalsModel(model, intervals) {
        var currentCount = model.count
        var newCount = intervals.length
        
        for (var i = 0; i < Math.max(currentCount, newCount); i++) {
            if (i < newCount) {
                if (i < currentCount) {
                    model.setProperty(i, "value", intervals[i])
                } else {
                    model.append({value: intervals[i]})
                }
            }
        }
        
        while (model.count > newCount) {
            model.remove(newCount)
        }
    }
    
    ListModel {
        id: addIntervalsModel
    }
    
    ListModel {
        id: subtractIntervalsModel
    }
    
    function getSafeAddIntervals() {
        var val = cfg_addIntervals
        if (val === undefined || val === null || val === "") {
            return "300,900,1800,3600"
        }
        return String(val)
    }
    
    function getSafeSubtractIntervals() {
        var val = cfg_subtractIntervals
        if (val === undefined || val === null || val === "") {
            return "300,900,1800,3600"
        }
        return String(val)
    }
    
    function initializeModels() {
        if (_initializing) {
            var addStr = cfg_addIntervals || "300,900,1800,3600"
            var subStr = cfg_subtractIntervals || "300,900,1800,3600"
            
            var addArr = parseIntervalsArray(addStr)
            for (var i = 0; i < addArr.length; i++) {
                addIntervalsModel.append({value: addArr[i]})
            }
            
            var subArr = parseIntervalsArray(subStr)
            for (var j = 0; j < subArr.length; j++) {
                subtractIntervalsModel.append({value: subArr[j]})
            }
            
            _initializing = false
        }
    }
    
    onCfg_addIntervalsChanged: {
        if (_initializing) {
            initializeModels()
        } else {
            var arr = parseIntervalsArray(getAddIntervalsString())
            updateIntervalsModel(addIntervalsModel, arr)
        }
    }
    
    onCfg_subtractIntervalsChanged: {
        if (_initializing) {
            initializeModels()
        } else {
            var arr = parseIntervalsArray(getSubtractIntervalsString())
            updateIntervalsModel(subtractIntervalsModel, arr)
        }
    }
    
    Component.onCompleted: {
        if (cfg_addIntervals || cfg_subtractIntervals) {
            initializeModels()
        } else {
            Qt.callLater(function() {
                if (!cfg_addIntervals) cfg_addIntervals = "300,900,1800,3600"
                if (!cfg_subtractIntervals) cfg_subtractIntervals = "300,900,1800,3600"
                initializeModels()
            })
        }
    }
    
    function updateAddInterval(index, value) {
        if (index >= 0 && index < addIntervalsModel.count) {
            addIntervalsModel.setProperty(index, "value", value)
        }
        var arr = []
        for (var i = 0; i < addIntervalsModel.count; i++) {
            arr.push(addIntervalsModel.get(i).value)
        }
        var newValue = arr.join(",")
        if (newValue === "") {
            newValue = "1"
        }
        cfg_addIntervals = String(newValue)
    }
    
    function removeAddInterval(index) {
        if (index >= 0 && index < addIntervalsModel.count) {
            addIntervalsModel.remove(index)
        }
        if (addIntervalsModel.count === 0) {
            addIntervalsModel.append({value: 1})
        }
        var arr = []
        for (var i = 0; i < addIntervalsModel.count; i++) {
            arr.push(addIntervalsModel.get(i).value)
        }
        var newValue = arr.join(",")
        cfg_addIntervals = String(newValue)
    }
    
    function addAddInterval() {
        addIntervalsModel.append({value: 1})
        var arr = []
        for (var i = 0; i < addIntervalsModel.count; i++) {
            arr.push(addIntervalsModel.get(i).value)
        }
        var newValue = arr.join(",")
        cfg_addIntervals = String(newValue)
    }
    
    function updateSubtractInterval(index, value) {
        if (index >= 0 && index < subtractIntervalsModel.count) {
            subtractIntervalsModel.setProperty(index, "value", value)
        }
        var arr = []
        for (var i = 0; i < subtractIntervalsModel.count; i++) {
            arr.push(subtractIntervalsModel.get(i).value)
        }
        var newValue = arr.join(",")
        if (newValue === "") {
            newValue = "1"
        }
        cfg_subtractIntervals = String(newValue)
    }
    
    function removeSubtractInterval(index) {
        if (index >= 0 && index < subtractIntervalsModel.count) {
            subtractIntervalsModel.remove(index)
        }
        if (subtractIntervalsModel.count === 0) {
            subtractIntervalsModel.append({value: 1})
        }
        var arr = []
        for (var i = 0; i < subtractIntervalsModel.count; i++) {
            arr.push(subtractIntervalsModel.get(i).value)
        }
        var newValue = arr.join(",")
        cfg_subtractIntervals = String(newValue)
    }
    
    function addSubtractInterval() {
        subtractIntervalsModel.append({value: 1})
        var arr = []
        for (var i = 0; i < subtractIntervalsModel.count; i++) {
            arr.push(subtractIntervalsModel.get(i).value)
        }
        var newValue = arr.join(",")
        cfg_subtractIntervals = String(newValue)
    }
    
    function formatInterval(seconds) {
        var hours = Math.floor(seconds / 3600)
        var minutes = Math.floor((seconds % 3600) / 60)
        var secs = seconds % 60
        
        if (hours > 0) {
            return hours + " " + i18n("hour") + (minutes > 0 ? " " + minutes + " " + i18n("min") : "")
        } else if (minutes > 0) {
            return minutes + " " + i18n("min") + (secs > 0 ? " " + secs + " " + i18n("sec") : "")
        } else {
            return secs + " " + i18n("sec")
        }
    }
    
    PlasmaComponents3.ScrollView {
        anchors.fill: parent
        
        ColumnLayout {
            width: parent.width
            
            Kirigami.InlineMessage {
                Layout.fillWidth: true
                type: Kirigami.MessageType.Information
                text: i18n("Configure the time intervals for adding and subtracting time from the stopwatch. You can add, remove, or modify intervals.")
                visible: true
            }
            
            Kirigami.Separator {
                Layout.fillWidth: true
            }
            
            Kirigami.Heading {
                level: 2
                text: i18n("Add Time Intervals")
                Layout.fillWidth: true
            }
            
            Repeater {
                id: addRepeater
                model: addIntervalsModel
                
                delegate: RowLayout {
                    Layout.fillWidth: true
                    
                    QQC2.SpinBox {
                        id: addSpinBox
                        from: 0
                        to: 86400
                        stepSize: 1
                        value: model.value
                        
                        onValueChanged: {
                            if (value !== model.value) {
                                root.updateAddInterval(index, value)
                            }
                        }
                    }
                    
                    PlasmaComponents3.Label {
                        text: root.formatInterval(addSpinBox.value)
                        Layout.minimumWidth: Kirigami.Units.gridUnit * 8
                    }
                    
                    PlasmaComponents3.Button {
                        icon.name: "list-remove"
                        text: i18n("Remove")
                        onClicked: {
                            root.removeAddInterval(index)
                        }
                    }
                }
            }
            
            PlasmaComponents3.Button {
                icon.name: "list-add"
                text: i18n("Add Interval")
                Layout.alignment: Qt.AlignLeft
                onClicked: {
                    root.addAddInterval()
                }
            }
            
            Kirigami.Separator {
                Layout.fillWidth: true
                Layout.topMargin: Kirigami.Units.gridUnit
            }
            
            Kirigami.Heading {
                level: 2
                text: i18n("Subtract Time Intervals")
                Layout.fillWidth: true
            }
            
            Repeater {
                id: subtractRepeater
                model: subtractIntervalsModel
                
                delegate: RowLayout {
                    Layout.fillWidth: true
                    
                    QQC2.SpinBox {
                        id: subtractSpinBox
                        from: 0
                        to: 86400
                        stepSize: 1
                        value: model.value
                        
                        onValueChanged: {
                            if (value !== model.value) {
                                root.updateSubtractInterval(index, value)
                            }
                        }
                    }
                    
                    PlasmaComponents3.Label {
                        text: root.formatInterval(subtractSpinBox.value)
                        Layout.minimumWidth: Kirigami.Units.gridUnit * 8
                    }
                    
                    PlasmaComponents3.Button {
                        icon.name: "list-remove"
                        text: i18n("Remove")
                        onClicked: {
                            root.removeSubtractInterval(index)
                        }
                    }
                }
            }
            
            PlasmaComponents3.Button {
                icon.name: "list-add"
                text: i18n("Add Interval")
                Layout.alignment: Qt.AlignLeft
                onClicked: {
                    root.addSubtractInterval()
                }
            }
            
            Item {
                Layout.fillHeight: true
            }
        }
    }
}
