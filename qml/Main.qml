import QtQuick 2.4
import Ubuntu.Components 1.3
import "database.js" as DB

MainView {

    objectName: "mainView"

    width: units.gu(45)
    height: units.gu(75)

    applicationName: "tasktracker.pranay"

    Page {

        id: page

        property int selectedTaskId: -1

        header: PageHeader {
            title: "Task Tracker"
        }

        ListModel {
            id: taskModel
        }

        function loadTasks() {

            taskModel.clear()

            var tasks = DB.getTasks()

            for (var i = 0; i < tasks.length; i++) {

                taskModel.append({
                    "taskid": tasks[i].id,
                    "title": tasks[i].title,
                    "description": tasks[i].description,
                    "priority": tasks[i].priority
                })
            }
        }

        Component.onCompleted: {

            DB.initialize()
            loadTasks()
        }

        Flickable {

            anchors.fill: parent

            contentWidth: parent.width
            contentHeight: contentColumn.height + units.gu(10)

            clip: true

            Column {

                id: contentColumn

                anchors.top: parent.top
                anchors.topMargin: units.gu(10)

                width: parent.width

                spacing: units.gu(2)

                Rectangle {

                    width: parent.width - units.gu(4)

                    height: units.gu(32)

                    anchors.horizontalCenter: parent.horizontalCenter

                    radius: units.gu(1)

                    border.width: 1

                    Column {

                        anchors.fill: parent

                        anchors.margins: units.gu(1)

                        spacing: units.gu(1)

                        TextField {

                            id: titleField

                            placeholderText: "Task Title"
                        }

                        TextArea {

                            id: descField

                            height: units.gu(10)

                            placeholderText: "Task Description"
                        }

                        OptionSelector {

                            id: priorityBox

                            model: [
                                "High",
                                "Medium",
                                "Low"
                            ]

                            selectedIndex: 0
                        }

                        Row {

                            spacing: units.gu(2)

                            Button {

                                text: "Add"

                                onClicked: {

                                    var priorityText = "High"

                                    if (priorityBox.selectedIndex === 1)
                                        priorityText = "Medium"

                                    if (priorityBox.selectedIndex === 2)
                                        priorityText = "Low"

                                    DB.addTask(
                                        titleField.text,
                                        descField.text,
                                        "2026-05-10",
                                        priorityText
                                    )

                                    page.loadTasks()

                                    titleField.text = ""
                                    descField.text = ""

                                    priorityBox.selectedIndex = 0
                                }
                            }

                            Button {

                                text: "Edit"

                                onClicked: {

                                    if (page.selectedTaskId !== -1) {

                                        var priorityText = "High"

                                        if (priorityBox.selectedIndex === 1)
                                            priorityText = "Medium"

                                        if (priorityBox.selectedIndex === 2)
                                            priorityText = "Low"

                                        DB.deleteTask(page.selectedTaskId)

                                        DB.addTask(
                                            titleField.text,
                                            descField.text,
                                            "2026-05-10",
                                            priorityText
                                        )

                                        page.loadTasks()

                                        titleField.text = ""
                                        descField.text = ""

                                        priorityBox.selectedIndex = 0

                                        page.selectedTaskId = -1
                                    }
                                }
                            }
                        }
                    }
                }

                ListView {

                    width: parent.width
                    height: units.gu(55)

                    model: taskModel

                    spacing: units.gu(1)

                    delegate: Rectangle {

                        width: parent.width - units.gu(4)

                        height: units.gu(16)

                        anchors.horizontalCenter: parent.horizontalCenter

                        radius: units.gu(1)

                        border.width: 1

                        color: priority === "High"
                               ? "#ffcccc"
                               : priority === "Medium"
                                 ? "#fff0b3"
                                 : "#ccffcc"

                        Row {

                            anchors.fill: parent

                            anchors.margins: units.gu(1)

                            spacing: units.gu(2)

                            Column {

                                width: parent.width - units.gu(16)

                                spacing: units.gu(0.5)

                                Label {

                                    text: title

                                    font.bold: true
                                }

                                Label {

                                    text: description

                                    wrapMode: Text.Wrap
                                }

                                Label {

                                    text: "Priority: " + priority
                                }
                            }

                            Column {

                                spacing: units.gu(1)

                                Button {

                                    text: "Edit"

                                    onClicked: {

                                        titleField.text = title
                                        descField.text = description

                                        if (priority === "High")
                                            priorityBox.selectedIndex = 0
                                        else if (priority === "Medium")
                                            priorityBox.selectedIndex = 1
                                        else
                                            priorityBox.selectedIndex = 2

                                        page.selectedTaskId = taskid
                                    }
                                }

                                Button {

                                    text: "Delete"

                                    onClicked: {

                                        DB.deleteTask(taskid)

                                        page.loadTasks()
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
