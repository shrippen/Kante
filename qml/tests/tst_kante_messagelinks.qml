import QtQuick
import QtTest
import Kante

/** A link in a message opens a web page or a mail, never a file or another program. */
TestCase {
    id: tc

    name: "KanteMessageLinks"
    when: windowShown

    Component { id: message; KanteMessage { width: 300; text: "x" } }

    function test_links_data() {
        return [
            { tag: "https", link: "https://example.org/a", opens: true },
            { tag: "http", link: "HTTP://example.org", opens: true },
            { tag: "mail", link: "mailto:ada@example.org", opens: true },
            { tag: "file", link: "file:///etc/hosts", opens: false },
            { tag: "program", link: "steam://run/1", opens: false },
            { tag: "relative", link: "notes.txt", opens: false }
        ]
    }

    function test_links(data) {
        compare(createTemporaryObject(message, tc).opens(data.link), data.opens)
    }
}
