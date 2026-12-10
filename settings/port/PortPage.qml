import QtQuick 2.0
import Sailfish.Silica 1.0
import Nemo.DBus 2.0
import org.nemomobile.systemsettings 1.0
import QtGraphicalEffects 1.0

Page {
    id: page

    DeviceInfo { id: deviceInfo }

    property string forumUrl: ""
    property string authorName: ""
    property string authorEmail: ""
    property bool dataAvailable: false
    property string deviceCodename: ""
    property string obsProjectUrl: ""

    DBusInterface {
        id: ssuDbus
        bus: DBus.SystemBus
        service: "org.nemo.ssu"
        path: "/org/nemo/ssu"
        iface: "org.nemo.ssu"
    }

    function fetchPortData() {
        var doc = new XMLHttpRequest();

        doc.onreadystatechange = function() {
            if (doc.readyState === XMLHttpRequest.DONE) {
                if (doc.status === 200) {
                    var data = JSON.parse(doc.responseText)

                    page.forumUrl = data.forum_url
                    page.authorName = data.author
                    page.authorEmail = data.author_email
                    page.dataAvailable = true
                }
            }
        }

        doc.open("GET", "https://verdanditeam.com/api/device/" + deviceInfo.model + "/info")
        doc.send()
    }

    function fetchDeviceSources(onResult) {
        function parseRepo(repos) {
            if (!repos) return null

            for (var i = 0; i < repos.length; i++) {
                var repo = repos[i]
                var isCommunityAdaptation = repo && repo[0] === "adaptation-community" && repo[1]

                if (isCommunityAdaptation) {
                    var obsRepo = repo[1]
                    var obsProject = obsRepo
                        .replace(/^https?:\/\/[^/]+\/obs\//, "")
                        .replace(/\/+$/, "")
                        .replace(/\/[^/]*$/, "")
                        .replace(/\//g, "")

                    var parts = obsProject.split(":").filter(function(p) { return p.length > 0 })
                    var hwIndex = parts.indexOf("hw")

                    if (hwIndex !== -1 && parts.length > hwIndex + 2) {
                        return {
                            device: parts[hwIndex + 2],
                            obsUrl: obsProject ? ("https://build.sailfishos.org/project/show/" + obsProject) : ""
                        }
                    }
                }
            }

            return null
        }
        var empty = { device: "", obsUrl: "" }

        ssuDbus.typedCall("listRepos", [{ "type": "b", "value": true }], function(repos) {
            var res = parseRepo(repos)
            if (res) {
                onResult(res)
            } else {
                ssuDbus.typedCall("listRepos", [{ "type": "b", "value": false }], function(releaseRepos) {
                    onResult(parseRepo(releaseRepos) || empty)
                }, function() { onResult(empty) })
            }
        }, function() { onResult(empty) })
    }

    Component.onCompleted: {
        fetchDeviceSources(function(dev) {
            deviceCodename = dev.device
            obsProjectUrl = dev.obsUrl
        })
        fetchPortData()
    }

    allowedOrientations: Orientation.All

    SilicaFlickable {
        anchors.fill: parent
        contentHeight: column.height

        Column {
            id: column

            width: page.width
            spacing: Theme.paddingLarge

            PageHeader {
                title: qsTr("About this Port")
            }

            Item {
                width: parent.width - (Theme.paddingLarge * 2)
                height: Theme.iconSizeExtraLarge
                anchors.horizontalCenter: parent.horizontalCenter

                Image {
                    id: logo
                    anchors.fill: parent
                    fillMode: Image.PreserveAspectFit
                    source: Qt.resolvedUrl("verdanditeam.svg")
                    sourceSize.width: width
                    sourceSize.height: height
                    visible: false
                }

                ColorOverlay {
                    anchors.fill: logo
                    source: logo
                    color: Theme.primaryColor
                }

            }

            SectionHeader {
                text: qsTr("Port Information")
            }

	    Grid {
                x: Theme.horizontalPageMargin
                columns: 2
                columnSpacing: Theme.paddingMedium
                rowSpacing: Theme.paddingMedium

                Label { text: qsTr("Device model"); font.pixelSize: Theme.fontSizeMedium; color: Theme.primaryColor }
                Label { text: deviceInfo.prettyName + (deviceCodename ? " (" + deviceCodename + ")" : ""); font.pixelSize: Theme.fontSizeMedium; color: Theme.highlightColor }

                Label { text: qsTr("Port developer"); font.pixelSize: Theme.fontSizeMedium; color: Theme.primaryColor }
                Label { text: dataAvailable ? authorName : qsTr("Unknown"); font.pixelSize: Theme.fontSizeMedium; color: Theme.highlightColor }
	    }

            SectionHeader {
                text: qsTr("Port Resources")
            }

            ValueButton {
                width: parent.width
                label: qsTr("Port webpage")
                value: dataAvailable ? "https://verdanditeam.com/device/" + deviceInfo.model : "https://verdanditeam.com/device/list"
                onClicked: Qt.openUrlExternally(dataAvailable ? "https://verdanditeam.com/device/" + deviceInfo.model : "https://verdanditeam.com/device/list")
            }

            ValueButton {
                width: parent.width
                label: qsTr("Port adaptation sources")
                value: dataAvailable ? obsProjectUrl : "https://github.com/VerdandiTeam/"
                onClicked: Qt.openUrlExternally(dataAvailable ? obsProjectUrl : "https://github.com/VerdandiTeam/")
            }

            ValueButton {
                width: parent.width
                label: qsTr("Port forum topic")
                value: dataAvailable ? (forumUrl) : "https://forum.sailfishos.org/t/the-verdanditeam-thread/34505"
                onClicked: Qt.openUrlExternally(dataAvailable ? (forumUrl) : "https://forum.sailfishos.org/t/the-verdanditeam-thread/34505")
            }

            SectionHeader {
                text: qsTr("Support & Contact")
            }

            Label {
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * Theme.horizontalPageMargin
                wrapMode: Text.Wrap
                font.pixelSize: Theme.fontSizeSmall
                color: Theme.secondaryColor
                text: qsTr("If you have any questions, need help, or are looking to contribute, we are happy to chat. Continued support for our users and our community is part of the quality we provide with Verdanditeam ports.")
            }

            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: Theme.paddingMedium

                Button {
                    text: qsTr("Email port developer")
                    onClicked: Qt.openUrlExternally("mailto://" + authorEmail)
                }

                Button {
                    text: qsTr("Telegram group")
                    onClicked: Qt.openUrlExternally("https://t.me/SFOSFanClub")
                }
            }

            Item {
                width: 1
                height: Theme.paddingMedium
            }

            Label {
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * Theme.horizontalPageMargin
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.Wrap
                font.pixelSize: Theme.fontSizeExtraSmall
                color: Theme.highlightColor
                text: qsTr("Thank you for choosing a Verdanditeam port!")
            }
        }
    }
}
