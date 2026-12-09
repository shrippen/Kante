import Kante

// The gallery's sortable table header (own file: Gallery.qml is at its line limit).
KanteTableHeader {
    columns: [{ title: "", width: KanteStyle.unit(14), sortable: false }, { title: "Ziel", width: 0 }, { title: "Format", width: KanteStyle.unit(70) }]
    sortable: true
    sortColumn: 1

    // The app owns the order: ascending, descending, none.
    onSortRequested: function (c) {
        if (sortColumn !== c) {
            sortColumn = c
            sortOrder = Qt.AscendingOrder
            return
        }
        if (sortOrder === Qt.AscendingOrder) {
            sortOrder = Qt.DescendingOrder
            return
        }
        sortColumn = -1
    }
}
