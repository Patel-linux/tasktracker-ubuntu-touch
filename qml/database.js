.pragma library
.import QtQuick.LocalStorage 2.0 as LS

function getDatabase() {

    return LS.LocalStorage.openDatabaseSync(
                "TaskTrackerDB",
                "1.0",
                "Task Database",
                1000000)
}

function initialize() {

    var db = getDatabase()

    db.transaction(function(tx) {

        tx.executeSql(
            'CREATE TABLE IF NOT EXISTS tasks('
            + 'id INTEGER PRIMARY KEY AUTOINCREMENT, '
            + 'title TEXT, '
            + 'description TEXT, '
            + 'duedate TEXT, '
            + 'priority TEXT)'
        )
    })
}

function addTask(title, description, duedate, priority) {

    var db = getDatabase()

    db.transaction(function(tx) {

        tx.executeSql(
            'INSERT INTO tasks(title, description, duedate, priority) VALUES(?,?,?,?)',
            [title, description, duedate, priority]
        )
    })
}

function getTasks() {

    var db = getDatabase()

    var results = []

    db.transaction(function(tx) {

        var rs = tx.executeSql('SELECT * FROM tasks')

        for (var i = 0; i < rs.rows.length; i++) {

            results.push(rs.rows.item(i))
        }
    })

    return results
}

function deleteTask(id) {

    var db = getDatabase()

    db.transaction(function(tx) {

        tx.executeSql(
            'DELETE FROM tasks WHERE id=?',
            [id]
        )
    })
}
