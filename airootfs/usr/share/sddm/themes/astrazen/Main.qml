import QtQuick

Rectangle {
    width: 1920; height: 1080
    gradient: Gradient {
        orientation: Gradient.Horizontal
        GradientStop { position: 0; color: "#4c1d95" }
        GradientStop { position: 1; color: "#0891b2" }
    }
    function login() { sddm.login(user.text, pass.text, sessionModel.lastIndex) }
    Column {
        anchors.centerIn: parent; spacing: 16
        Image { source: "logo.png"; width: 160; height: 160; fillMode: Image.PreserveAspectFit; anchors.horizontalCenter: parent.horizontalCenter }
        Rectangle {
            width: 320; height: 44; radius: 12; color: "#2e1065"
            TextInput { id: user; anchors.fill: parent; anchors.margins: 12; color: "white"; text: userModel.lastUser; KeyNavigation.tab: pass }
        }
        Rectangle {
            width: 320; height: 44; radius: 12; color: "#2e1065"
            TextInput { id: pass; anchors.fill: parent; anchors.margins: 12; color: "white"; echoMode: TextInput.Password; focus: true; onAccepted: login() }
        }
        Text { id: msg; color: "white"; text: "Type your password and press Enter"; anchors.horizontalCenter: parent.horizontalCenter }
    }
    Connections { target: sddm; function onLoginFailed() { msg.text = "Wrong password, try again"; pass.text = "" } }
}
