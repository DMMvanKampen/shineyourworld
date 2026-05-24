import QtQuick 2.7
import Lomiri.Components 1.3
import Lomiri.Components.Popups 1.3

Dialog {
    id: dialog
    title: i18n.tr("About")

    Label {
        width: parent.width
        wrapMode: Text.WordWrap
        text: i18n.tr("This is an example shopping list app designed to teach Ununtu Touch app development. Shine your World is a webshop for photos in different sizes and materials.")
    }

    Button {
        text: i18n.tr("Close")
        onClicked: PopupUtils.close(dialog)
    }
}
