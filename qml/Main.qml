/*
 * Copyright (C) 2026  Diana van Kampen
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation; version 3.
 *
 * shineyourworld is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program.  If not, see <http://www.gnu.org/licenses/>.
 */

import QtQuick 2.7
import Lomiri.Components 1.3
import Lomiri.Components.Popups 1.3
//import QtQuick.Controls 2.2
import QtQuick.Layouts 1.3
import Qt.labs.settings 1.0
import QtQuick.LocalStorage 2.7

MainView {
    id: root
    objectName: 'mainView'
    applicationName: 'shineyourworld.diana'
    automaticOrientation: true

    width: units.gu(45)
    height: units.gu(75)
    // backgroundColor: LomiriColors.blue
    
    property bool selectionMode : true
    property string itemPriceURL: "https://apishineyourworld.codefounders.nl/itemprice.php?itemname="

    property string dbName: "shoppinglist.db"
    property string dbVersion: "1.0"
    property string dbDescription: "Database for Shine your World"
    property int dbEstimatedSize: 1000000
    property var db: LocalStorage.openDatabaseSync(dbName, dbVersion, dbDescription, dbEstimatedSize)
    property string shoppingListTable: "shoppinglist"

    function getItemPrice(item) {
            var xhr = new XMLHttpRequest();
            xhr.onreadystatechange = function() {
                if (xhr.readyState === XMLHttpRequest.DONE) {
                    var result = JSON.parse(xhr.responseText.toString());
                        item.price = result.price;
                }
            }
            xhr.open("GET", itemPriceURL + encodeURIComponent(item.name));            
            xhr.send();
        } 
    //database
    function initializeShoppingList() {
        db.transaction(function(tx) {
            tx.executeSql('CREATE TABLE IF NOT EXISTS ' + shoppingListTable + ' (name TEXT, selected INTEGER)');
            var results = tx.executeSql('SELECT rowid, name, selected FROM ' + shoppingListTable);
            //update ListModel
            for (var i = 0; i < results.rows.length; i++) {
                shoppingListModel.append({
                    "rowid": results.rows.item(i).rowid, 
                    "name": results.rows.item(i).name, 
                    "price": 0, 
                    "selected": results.rows.item(i).selected
                });
                getItemPrice(shoppingListModel.get(shoppingListModel.count - 1));
            }
        })
    }
    Page {
        id: page
        anchors.fill: parent
        
        Component.onCompleted: initializeShoppingList()

        header: PageHeader {
            id: header
            title: i18n.tr('Shine your World')
            subtitle: i18n.tr('Webshop for photos in different sizes and materials.')
            // StyleHints {
            //     foregroundColor: "pink"
            // } 
        }

        Label {
            anchors {
                top: header.bottom
                left: parent.left
                right: parent.right
                bottom: parent.bottom
            }
            //text: i18n.tr('Hello World!')

            verticalAlignment: Label.AlignVCenter
            horizontalAlignment: Label.AlignHCenter
        }
        Text {
            property string fontSize: "medium"
            font.pixelSize: FontUtils.sizeToPixels("large")
        }
        Button {
            id: buttonAdd
            anchors {
                top: header.bottom
                right: parent.right
                topMargin: units.gu(2)
                rightMargin: units.gu(2)
            }
            text: i18n.tr('Add')
            color: "pink"
            onClicked: {
                shoppingListModel.addItem(textFieldInput.text, false)
                textFieldInput.text = ""
            }
        }
        TextField {
            id: textFieldInput
            anchors {
                top: header.bottom
                left: parent.left
                topMargin: units.gu(2)
                leftMargin: units.gu(2)
            }
            placeholderText: i18n.tr('Enter your format here.')
        }
        ListModel {
            id: shoppingListModel
            
            //Add
            function addItem(name, selected) {
                db.transaction(function(tx) {
                    var result = tx.executeSql('INSERT INTO ' + shoppingListTable + ' (name, selected) VALUES (?, ?)', [name, selected]);
                    var rowid = Number(result.insertId);
                    shoppingListModel.append({"rowid": rowid, "name": name, "price": 0, "selected": selected});
                    getItemPrice(shoppingListModel.get(shoppingListModel.count - 1));
                });              
            }
            // //Remove id
            // function removeItem(name, selected) {
            //     shoppingListModel.append({"rowid": rowid, "name": name, "price": 0, "selected": selected});
            //     getItemPrice(shoppingListModel.get(shoppingListModel.count - 1));
            // }
            // //Remove selected
            // function removeSelectedItem(name, selected) {
            //     shoppingListModel.append({"rowid": rowid, "name": name, "price": 0, "selected": selected});
            //     getItemPrice(shoppingListModel.get(shoppingListModel.count - 1));
            // }
            // //Remove all
            // function removeAllItems(name, selected) {
            //     shoppingListModel.append({"name": name, "price": 0, "selected": selected});
            //     getItemPrice(shoppingListModel.get(shoppingListModel.count - 1));
            // }
            // //toggle selection mode
            // function toggleSelectionStatus(name, selected) {
            //     shoppingListModel.append({"name": name, "price": 0, "selected": selected});
            //     getItemPrice(shoppingListModel.get(shoppingListModel.count - 1));
            // }
        }
        ListView {
            id: shoppingListView
            
            anchors {
                top: textFieldInput.bottom
                left: parent.left
                right: parent.right
                bottom: buttonRow.top
                topMargin: units.gu(2)
            }
            model: shoppingListModel
            
            delegate: ListItem {
                // ListItemLayout {
                //     title.text: name
                //     title.color: "white"
                // }
                leadingActions: ListItemActions {
                    actions: [
                        Action {
                            iconName: "delete"
                            onTriggered: shoppingListModel.removeItem(index)
                        }
                    ]
                }  
                Text {
                    text: price 
                    anchors {
                        right: parent.right
                        verticalCenter: parent.verticalCenter
                        rightMargin: units.gu(2)
                    }
                    //color: "white"
                }
                color: {
                    if (index % 2) 
                        return theme.palette.normal.selection;
                    else 
                        return theme.palette.normal.background;
                }
                
                onClicked: {
                    console.log("Clicked:", name)
                }
                Row {
                    anchors.fill: parent
                    anchors.margins: units.gu(2)
                    anchors.leftMargin: units.gu(4)
                    spacing: units.gu(2)
                        
                    CheckBox {
                        visible: page.selectionMode
                        checked: shoppingListModel.get(index).selected
                    }
                    Label {
                        text: name
                        anchors.verticalCenter: parent.verticalCenter
                    }                
                }
                MouseArea {
                    anchors.fill: parent
                    onPressAndHold: page.selectionMode = true;
                    onClicked: {
                        if(page.selectionMode) {
                            shoppingListModel.get(index).selected = !shoppingListModel.get(index).selected;
                            shoppingListView.refresh();
                        }                
                    }
                }   
            }
            function refresh() {
                // Force the ListView to update its delegates
                var tmp = model;
                model = null;
                model = tmp;
            }
            function removeSelectedItems() {
                for (var i = shoppingListModel.count - 1; i >= 0; i--) {
                    if (shoppingListModel.get(i).selected) {
                        shoppingListModel.remove(i);
                    }
                }
            }
        }
        Row {
            id: buttonRow
            spacing: units.gu(1)
            anchors {
                bottom: parent.bottom
                left: parent.left
                right: parent.right
                topMargin: units.gu(1)
                bottomMargin: units.gu(2)
                leftMargin: units.gu(2)
                rightMargin: units.gu(2)
            }
            Button {
                id: buttonRemoveAll
                text: i18n.tr('Remove all...')
                width: parent.width / 2 - units.gu(0.5)
                onClicked: PopupUtils.open(removeAllDialog)
            }
            Button {
                id: buttonRemoveSelected
                text: i18n.tr('Remove selected...')
                width: parent.width / 2 - units.gu(0.5)
                onClicked: PopupUtils.open(removeSelectedDialog)
            }
            
        }
        Component {
            id: removeAllDialog
            OKCancelDialog {
                title: i18n.tr("Remove all items")
                text: i18n.tr("Are you sure?")
                onDoAction: shoppingListModel.clear()
            }
        }
        Component {
            id: removeSelectedDialog
            OKCancelDialog {
                title: i18n.tr("Remove selected items")
                text: i18n.tr("Are you sure?")
                //onDoAction: console.log("Removing selected items")
                onDoAction: {
                    shoppingListView.removeSelectedItems()
                    page.selectionMode = false
                }
            }
        }
        Component {
            id: aboutDialog
            AboutDialog{}            
        } 
        // function getItemPrice(item) {
        //     var xhr = new XMLHttpRequest();
        //     xhr.onreadystatechange = function() {
        //         if (xhr.readyState === XMLHttpRequest.DONE) {
        //             var result = JSON.parse(xhr.responseText.toString());
        //                 item.price = result.price;
        //         }
        //     }
        //     xhr.open("GET", itemPriceURL + encodeURIComponent(item.name));            
        //     xhr.send();
        // }  
    }
    ActionBar {
        id: actionBar
        anchors {
            top: parent.top
            right: parent.right
            topMargin: units.gu(1)
            rightMargin: units.gu(1)
        }
        numberOfSlots: 1
        actions: [
            Action {
                iconName: "settings"
                text: i18n.tr("Settings")
            },
            Action {
                iconName: "info"
                text: i18n.tr("About")
                onTriggered: PopupUtils.open(aboutDialog)
            },
            Action {
                iconName: "Selection"
                text: page.selectionMode
                      ? i18n.tr("Selection OFF")
                      : i18n.tr("Selection ON")
                onTriggered: {
                    page.selectionMode = !page.selectionMode
                }
            }
        ]
    }
}
