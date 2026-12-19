import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM
import org.kde.kquickcontrols as KQuickControls
import org.kde.taskmanager as TaskManager
import org.kde.iconthemes as KIconThemes

KCM.SimpleKCM {
    id: root

    property alias cfg_showNames: showNamesCheckbox.checked
    property bool cfg_showNamesDefault
    property alias cfg_showIcons: showIconsCheckbox.checked
    property bool cfg_showIconsDefault
    property alias cfg_layoutOrientation: layoutOrientationComboBox.currentIndex
    property int cfg_layoutOrientationDefault
    property alias cfg_buttonShape: buttonShapeComboBox.currentIndex
    property int cfg_buttonShapeDefault
    property alias cfg_cornerRadius: cornerRadiusSpinBox.value
    property int cfg_cornerRadiusDefault
    property alias cfg_buttonWidth: buttonWidthSpinBox.value
    property int cfg_buttonWidthDefault
    property alias cfg_buttonHeight: buttonHeightSpinBox.value
    property int cfg_buttonHeightDefault
    property alias cfg_colorUnselected: colorUnselectedCheckbox.checked
    property bool cfg_colorUnselectedDefault
    property alias cfg_unselectedOpacity: unselectedOpacitySlider.value
    property double cfg_unselectedOpacityDefault
    property alias cfg_invertSelectionSizing: invertSelectionSizingCheckbox.checked
    property bool cfg_invertSelectionSizingDefault
    property alias cfg_sizeRatio: sizeRatioSlider.value
    property double cfg_sizeRatioDefault
    property alias cfg_animationDuration: animationDurationSpinBox.value
    property int cfg_animationDurationDefault
    property alias cfg_defaultIconStyle: defaultIconStyleComboBox.currentIndex
    property int cfg_defaultIconStyleDefault
    property alias cfg_reverseOrder: reverseOrderCheckbox.checked
    property bool cfg_reverseOrderDefault
    property string cfg_activityColors
    property string cfg_activityColorsDefault
    property string cfg_activityIcons
    property string cfg_activityIconsDefault
    property string cfg_customSortOrder
    property string cfg_customSortOrderDefault

    property var activitiesModel: []

    readonly property var sortedActivitiesModel: {
        var current = root.activitiesModel ? root.activitiesModel.slice() : [];
        try {
            var order = JSON.parse(cfg_customSortOrder || "[]");
            if (order && order.length > 0) {
                current.sort(function(a, b) {
                    var idxA = order.indexOf(a);
                    var idxB = order.indexOf(b);
                    if (idxA === -1) idxA = 999;
                    if (idxB === -1) idxB = 999;
                    return idxA - idxB;
                });
            }
        } catch (e) {}
        return current;
    }

    TaskManager.ActivityInfo {
        id: actInfo
        Component.onCompleted: root.activitiesModel = actInfo.runningActivities()
        onNumberOfRunningActivitiesChanged: {
            var current = actInfo.runningActivities();
            if (JSON.stringify(root.activitiesModel) !== JSON.stringify(current)) {
                root.activitiesModel = current;
            }
        }
        onNamesOfRunningActivitiesChanged: {
            var current = actInfo.runningActivities();
            if (JSON.stringify(root.activitiesModel) !== JSON.stringify(current)) {
                root.activitiesModel = current;
            }
        }
    }

    // Helper to reorder activities
    function moveActivity(fromIndex, toIndex) {
        var arr = root.sortedActivitiesModel.slice();
        if (fromIndex < 0 || fromIndex >= arr.length || toIndex < 0 || toIndex >= arr.length) return;
        var item = arr.splice(fromIndex, 1)[0];
        arr.splice(toIndex, 0, item);
        cfg_customSortOrder = JSON.stringify(arr);
    }

    // Helper functions for custom activity colors
    function getActivityColor(id) {
        try {
            var colors = JSON.parse(cfg_activityColors);
            return colors[id] || "";
        } catch (e) {
            return "";
        }
    }

    function updateActivityColor(id, colorHex) {
        var colors = {};
        try {
            colors = JSON.parse(cfg_activityColors);
        } catch (e) {}
        colors[id] = colorHex;
        cfg_activityColors = JSON.stringify(colors);
    }

    function resetActivityColor(id) {
        var colors = {};
        try {
            colors = JSON.parse(cfg_activityColors);
        } catch (e) {}
        delete colors[id];
        cfg_activityColors = JSON.stringify(colors);
    }

    // Helper functions for custom activity icons
    function getActivityIcon(id, index) {
        try {
            var icons = JSON.parse(cfg_activityIcons);
            if (icons && icons[id] !== undefined && icons[id] !== "") {
                return icons[id];
            }
        } catch (e) {}
        
        var style = defaultIconStyleComboBox.currentIndex;
        var roman = ["I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX"];
        if (style === 0 && index >= 0 && index < 9) return Qt.resolvedUrl((index + 1) + ".svg");
        if (style === 1 && index >= 0 && index < 9) return Qt.resolvedUrl("icons/bubbles/black/" + (index + 1) + ".svg");
        if (style === 2 && index >= 0 && index < 9) return Qt.resolvedUrl("icons/arabic/white/" + (index + 1) + ".png");
        if (style === 3 && index >= 0 && index < 9) return Qt.resolvedUrl("icons/arabic/black/" + (index + 1) + ".png");
        if (style === 4 && index >= 0 && index < 9) return Qt.resolvedUrl("icons/roman/white/" + roman[index] + ".png");
        if (style === 5 && index >= 0 && index < 9) return Qt.resolvedUrl("icons/roman/black/" + roman[index] + ".png");
        return actInfo.activityIcon(id) || "activities";
    }

    function updateActivityIcon(id, iconName) {
        var icons = {};
        try {
            icons = JSON.parse(cfg_activityIcons);
        } catch (e) {}
        icons[id] = iconName;
        cfg_activityIcons = JSON.stringify(icons);
    }

    function resetActivityIcon(id) {
        var icons = {};
        try {
            icons = JSON.parse(cfg_activityIcons);
        } catch (e) {}
        delete icons[id];
        cfg_activityIcons = JSON.stringify(icons);
    }

    // IconDialog instance for picking custom icons
    KIconThemes.IconDialog {
        id: iconDialog
        property string targetActivityId: ""
        onAccepted: {
            if (targetActivityId !== "" && iconName !== "") {
                root.updateActivityIcon(targetActivityId, iconName);
            }
            targetActivityId = "";
        }
        onRejected: {
            targetActivityId = "";
        }
    }

    Kirigami.FormLayout {
        CheckBox {
            id: showNamesCheckbox
            Kirigami.FormData.label: i18n("Display Name:")
            text: i18n("Show activity names in buttons")
        }

        CheckBox {
            id: showIconsCheckbox
            Kirigami.FormData.label: i18n("Display Icon:")
            text: i18n("Show icons in buttons")
        }

        CheckBox {
            id: colorUnselectedCheckbox
            Kirigami.FormData.label: i18n("Color Unselected:")
            text: i18n("Apply custom color to unselected buttons")
        }

        RowLayout {
            Kirigami.FormData.label: i18n("Unselected Opacity:")
            enabled: colorUnselectedCheckbox.checked
            spacing: Kirigami.Units.smallSpacing

            Slider {
                id: unselectedOpacitySlider
                from: 0.0
                to: 1.0
                stepSize: 0.05
                Layout.fillWidth: true
            }

            Label {
                text: Math.round(unselectedOpacitySlider.value * 100) + "%"
                Layout.preferredWidth: Kirigami.Units.gridUnit * 2
            }
        }

        CheckBox {
            id: invertSelectionSizingCheckbox
            Kirigami.FormData.label: i18n("Invert Selection Sizing:")
            text: i18n("Make unselected buttons expand instead of the selected one")
        }

        RowLayout {
            Kirigami.FormData.label: i18n("Sizing Scale Ratio:")
            spacing: Kirigami.Units.smallSpacing

            Slider {
                id: sizeRatioSlider
                from: 1.0
                to: 2.0
                stepSize: 0.05
                Layout.fillWidth: true
            }

            Label {
                text: Math.round(sizeRatioSlider.value * 100) + "%"
                Layout.preferredWidth: Kirigami.Units.gridUnit * 2
            }
        }

        ComboBox {
            id: layoutOrientationComboBox
            Kirigami.FormData.label: i18n("Orientation:")
            model: [i18n("Stacked (Vertical)"), i18n("Side-by-side (Horizontal)")]
        }

        ComboBox {
            id: buttonShapeComboBox
            Kirigami.FormData.label: i18n("Button Shape:")
            model: [i18n("Rectangle"), i18n("Pill"), i18n("Circle"), i18n("Rounded Rectangle")]
        }

        SpinBox {
            id: cornerRadiusSpinBox
            Kirigami.FormData.label: i18n("Corner Radius:")
            from: 1
            to: 100
            stepSize: 1
            visible: buttonShapeComboBox.currentIndex === 3
        }

        SpinBox {
            id: buttonWidthSpinBox
            Kirigami.FormData.label: i18n("Button Width:")
            from: 20
            to: 500
            stepSize: 5
        }

        SpinBox {
            id: buttonHeightSpinBox
            Kirigami.FormData.label: i18n("Button Height:")
            from: 10
            to: 200
            stepSize: 2
        }

        SpinBox {
            id: animationDurationSpinBox
            Kirigami.FormData.label: i18n("Resize Animation (ms):")
            from: 0
            to: 5000
            stepSize: 50
        }

        ComboBox {
            id: defaultIconStyleComboBox
            Kirigami.FormData.label: i18n("Icon Theme:")
            model: [i18n("Bubbles White"), i18n("Bubbles Black"), i18n("Arabic White"), i18n("Arabic Black"), i18n("Roman White"), i18n("Roman Black"), i18n("None")]
        }

        CheckBox {
            id: reverseOrderCheckbox
            Kirigami.FormData.label: i18n("Reverse Order:")
            text: i18n("Reverse the order of activity buttons")
        }

        Kirigami.Separator {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: i18n("Custom Activity Styles")
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: Kirigami.Units.smallSpacing

            Repeater {
                model: root.sortedActivitiesModel

                delegate: RowLayout {
                    spacing: Kirigami.Units.gridUnit * 0.5

                    // Reorder buttons
                    RowLayout {
                        spacing: 2

                        Button {
                            display: AbstractButton.IconOnly
                            icon.name: "go-up"
                            text: "↑"
                            enabled: index > 0
                            ToolTip.text: "Move up"
                            ToolTip.visible: hovered
                            onClicked: root.moveActivity(index, index - 1)
                        }

                        Button {
                            display: AbstractButton.IconOnly
                            icon.name: "go-down"
                            text: "↓"
                            enabled: index < root.sortedActivitiesModel.length - 1
                            ToolTip.text: "Move down"
                            ToolTip.visible: hovered
                            onClicked: root.moveActivity(index, index + 1)
                        }
                    }

                    Kirigami.Icon {
                        source: root.getActivityIcon(modelData, index)
                        Layout.preferredWidth: Kirigami.Units.iconSizes.small
                        Layout.preferredHeight: Kirigami.Units.iconSizes.small
                    }

                    Label {
                        text: actInfo.activityName(modelData) || "Unnamed Activity"
                        Layout.fillWidth: true
                        font.bold: true
                    }

                    // Color customization group
                    RowLayout {
                        spacing: Kirigami.Units.smallSpacing

                        KQuickControls.ColorButton {
                            id: colorPicker
                            property bool colorInitialized: false
                            ToolTip.text: "Change button color"
                            ToolTip.visible: hovered

                            Component.onCompleted: {
                                var c = root.getActivityColor(modelData);
                                color = c ? c : Kirigami.Theme.highlightColor;
                                colorInitialized = true;
                            }

                            onColorChanged: {
                                if (colorInitialized) {
                                    root.updateActivityColor(modelData, color.toString());
                                }
                            }
                        }

                        Button {
                            text: i18n("Reset Color")
                            display: AbstractButton.IconOnly
                            icon.name: "edit-clear"
                            ToolTip.text: i18n("Reset to default theme color")
                            ToolTip.visible: hovered
                            onClicked: {
                                colorPicker.colorInitialized = false;
                                colorPicker.color = Kirigami.Theme.highlightColor;
                                colorPicker.colorInitialized = true;
                                root.resetActivityColor(modelData);
                            }
                        }
                    }

                    // Separator between color and icon picker
                    Kirigami.Separator {
                        Layout.preferredHeight: Kirigami.Units.gridUnit
                    }

                    // Icon customization group
                    RowLayout {
                        spacing: Kirigami.Units.smallSpacing

                        Button {
                            id: iconSelectBtn
                            ToolTip.text: "Change button icon"
                            ToolTip.visible: hovered

                            contentItem: Kirigami.Icon {
                                source: root.getActivityIcon(modelData, index)
                                implicitWidth: Kirigami.Units.iconSizes.small
                                implicitHeight: Kirigami.Units.iconSizes.small
                            }

                            onClicked: {
                                iconDialog.targetActivityId = modelData;
                                iconDialog.open();
                            }
                        }

                        Button {
                            display: AbstractButton.IconOnly
                            icon.name: "edit-clear"
                            ToolTip.text: i18n("Reset to default activity icon")
                            ToolTip.visible: hovered
                            onClicked: {
                                root.resetActivityIcon(modelData);
                            }
                        }
                    }
                }
            }
        }
    }
}
