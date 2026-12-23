.pragma library

// Finds parts of a component in its tree of children, for the tests.
// Depth first, a parent before its children:
//   Parts.named(chart, "kanteRange")
//   Parts.first(row, c => c.border !== undefined)

// Every item below `item` that `pred` accepts.
function all(item, pred) {
    let found = []
    for (const child of item.children) {
        found = found.concat(allWithSelf(child, pred))
    }
    return found
}

// The same, `item` included.
function allWithSelf(item, pred) {
    const own = pred(item) ? [item] : []
    return own.concat(all(item, pred))
}

// The first item below `item` that `pred` accepts, or null.
function first(item, pred) {
    for (const child of item.children) {
        const found = firstWithSelf(child, pred)
        if (found) {
            return found
        }
    }
    return null
}

// The same, `item` included; null for no item.
function firstWithSelf(item, pred) {
    if (!item) {
        return null
    }
    return pred(item) ? item : first(item, pred)
}

// Every item below `item` with this objectName.
function named(item, name) {
    return all(item, c => c.objectName === name)
}

// The first item below `item` with this objectName, or null.
function firstNamed(item, name) {
    return first(item, c => c.objectName === name)
}

// What is on screen, `item` included: a hidden item hides all below it.
function allShown(item, pred) {
    if (!item.visible) {
        return []
    }
    let found = pred(item) ? [item] : []
    for (const child of item.children) {
        found = found.concat(allShown(child, pred))
    }
    return found
}

// The matches nearest `item`, itself included: none is searched inside.
function outermost(item, pred) {
    if (pred(item)) {
        return [item]
    }
    let found = []
    for (const child of item.children) {
        found = found.concat(outermost(child, pred))
    }
    return found
}
