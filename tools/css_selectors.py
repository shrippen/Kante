"""CSS selectors as far as the checks need them: lists, :is() and :where(), specificity, matching."""
import re
from functools import lru_cache

# One simple selector: a pseudo class or element (its arguments are read apart), class, id, attribute, type
SIMPLE = re.compile(r"::?[\w-]+|[.#][\w-]+|\[[^\]]*\]|[\w-]+")
ATTRIBUTE = re.compile(r'\[([\w-]+)(?:="?([^"\]]*)"?)?\]')
COMBINATORS = " >+~"


def depths(text):
    """(position, character, bracket depth) per character; a bracket has the depth outside of it."""
    depth = 0
    for at, char in enumerate(text):
        depth -= char in ")]"
        yield at, char, depth
        depth += char in "(["


def split_list(text):
    """The selectors of a list: ":is(a,:not(b)) c,d" -> [":is(a,:not(b)) c", "d"]."""
    cuts = [-1, *(at for at, char, depth in depths(text) if char == "," and not depth), len(text)]
    return [text[a + 1:b].strip() for a, b in zip(cuts, cuts[1:])]


def closing(text, opening):
    """Position of the bracket that closes the one at this position."""
    return next(opening + at for at, char, depth in depths(text[opening:]) if at and char == ")" and not depth)


@lru_cache(maxsize=None)
def unfold(selector):
    """One selector per choice of its :is() and :where(): ".a :is(b,.c)" -> ".a b", ".a .c"."""
    for at, char, depth in depths(selector):
        found = not depth and char == ":" and re.match(r":(is|where)\(", selector[at:])
        if not found:
            continue
        end = closing(selector, at + found.end() - 1)
        head, tail = selector[:at], selector[end + 1:]
        out = []
        for choice in split_list(selector[at + found.end():end]):
            # "&" keeps a type apart from what stands before it in the compound: ".x&button"
            glue = "&" if choice[0].isalpha() and head and head[-1] not in COMBINATORS else ""
            out += unfold(head + glue + choice + tail)
        return tuple(out)
    return (selector,)


@lru_cache(maxsize=None)
def compounds(selector):
    """((compound, combinator behind it), ...); the last one, the subject, has none."""
    spaced = re.sub(r"\s+", " ", selector.strip())
    out, start, joint = [], 0, ""
    for at, char, depth in depths(spaced):
        if depth or char not in COMBINATORS:
            if joint:
                out.append((spaced[start:at - len(joint)], joint.strip() or " "))
                start, joint = at, ""
            continue
        joint += char
    return (*out, (spaced[start:], ""))


@lru_cache(maxsize=None)
def simples(compound):
    """((name, arguments or None), ...) of a compound selector."""
    out, at = [], 0
    while found := SIMPLE.search(compound, at):
        name, at, args = found.group(0), found.end(), None
        if compound[at:at + 1] == "(":
            end = closing(compound, at)
            args, at = compound[at + 1:end], end + 1
        out.append((name, args))
    return tuple(out)


@lru_cache(maxsize=None)
def specificity(selector):
    """(ids, classes, types) as the cascade counts them."""
    total = [0, 0, 0]
    for compound, _ in compounds(selector):
        for name, args in simples(compound):
            if name == ":where":
                continue
            if name in (":is", ":not", ":has"):
                total = [t + n for t, n in zip(total, max(map(specificity, split_list(args))))]
                continue
            kind = 0 if name[0] == "#" else 2 if name.startswith("::") or name[0].isalpha() else 1
            total[kind] += 1
    return tuple(total)


def fits(compound, element, states):
    """Whether the element {"tag", "classes", "attrs"} in these states is one the compound means."""
    return all(fits_one(name, args, element, states) for name, args in simples(compound))


def fits_one(name, args, element, states):
    if name.startswith("::"):
        return False
    if name[0] == ".":
        return name[1:] in element["classes"]
    if name[0] == "#":
        return False
    if name[0] == "[":
        found = ATTRIBUTE.fullmatch(name)
        if not found or found.group(1) not in element["attrs"]:
            return False
        return found.group(2) in (None, element["attrs"][found.group(1)])
    if name == ":not":
        return not any(fits(choice, element, states) for choice in split_list(args))
    if name == ":root":
        return element["tag"] == "html"
    # What stands inside is not known here: take the rule to apply
    if name == ":has":
        return True
    if name[0] == ":":
        return name in states
    return name == element["tag"]
