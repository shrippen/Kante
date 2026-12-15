import QtQuick

/**
 * A live picture through a colour chain on the graphics card (Klappe Companion's camera
 * monitor): the phone's picture to a camera's log space, then the show's look LUT.
 *
 *   picture ─decode→ linear ─matrix→ linear ─encode→ curve ─lut→ look ─strength→ mixed
 *
 *   source      the picture: an item such as a VideoOutput, copied by a ShaderEffectSource that
 *               hides it (the original is not drawn while this is visible); place this where
 *               the picture was
 *   decode      how the picture is encoded: "srgb" (default, the sRGB curve) or "linear"
 *   matrix      3x3 on linear RGB, such as phone gamut to target gamut: a matrix4x4 with the
 *               3x3 in its upper left, or a list of nine numbers, row-major. Default identity
 *   encode      the curve the LUT expects as input: "acescct" (default), "logc3" (ARRI LogC3,
 *               EI 800), "srgb" or "linear"
 *   lutSource   the 3D LUT as a strip picture, `lutSize` tiles of lutSize x lutSize side by
 *               side (width lutSize^2, height lutSize): tile = blue, x in the tile = red,
 *               y = green (row 0 = green 0). Empty: no LUT, the rest of the chain still applies
 *   lutSize     N of the LUT, 2 to 65 (default 33)
 *   strength    0 to 1: how much of the result is mixed into the picture (1: all)
 *
 * The result is clamped to 0 to 1, alpha 1. Curves: ACEScct is Academy S-2016-001; LogC3 is
 * ARRI's "Alexa Log C Curve" with the EI 800 parameters. `decodeAt` and `encodeAt` are the
 * CPU reference of the curves. The shader is KanteLutLayer.frag.qsb, built from the .frag file
 * next to it (tools/build-shaders.sh); an app copies both with the module.
 */
ShaderEffect {
    id: layer

    property Item source
    property string decode: "srgb"
    property var matrix: Qt.matrix4x4()
    property string encode: "acescct"
    property url lutSource
    property int lutSize: 33
    property real strength: 1

    // The copy of the source the shader reads; the source itself is not drawn any more.
    property Item picture: ShaderEffectSource {
        sourceItem: layer.source
        hideSource: layer.visible
        live: true
        smooth: true
        visible: false
    }

    // The LUT strip; linear filtering only inside a tile (the shader keeps to texel centres).
    property Item lutTexture: Image {
        source: layer.lutSource
        smooth: true
        mipmap: false
        visible: false
    }

    readonly property var _decodeModes: ({ linear: 0, srgb: 1 })
    readonly property var _encodeModes: ({ linear: 0, srgb: 1, acescct: 2, logc3: 3 })

    // The shader's uniforms (a property of the effect is the uniform of the same name).
    readonly property real decodeMode: _decodeModes[layer.decode] ?? _decodeModes.srgb
    readonly property real encodeMode: _encodeModes[layer.encode] ?? _encodeModes.acescct
    readonly property real lutOn: layer.lutSource.toString() !== "" ? 1 : 0
    readonly property matrix4x4 chain: {
        const m = layer.matrix
        if (m === undefined || m === null) {
            return Qt.matrix4x4()
        }
        if (m.length === 9) {
            return Qt.matrix4x4(m[0], m[1], m[2], 0, m[3], m[4], m[5], 0, m[6], m[7], m[8], 0, 0, 0, 0, 1)
        }
        return m
    }

    /** The linear value of `v` (0 to 1) in the picture's encoding `name`: "srgb" or "linear". */
    function decodeAt(name, v) {
        if (name === "srgb") {
            return v <= 0.04045 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4)
        }
        return v
    }

    /** The LUT input value for linear `v`: "acescct", "logc3", "srgb" or "linear", unclamped. */
    function encodeAt(name, v) {
        if (name === "acescct") {
            return v <= 0.0078125 ? 10.5402377416545 * v + 0.0729055341958355 : (Math.log2(v) + 9.72) / 17.52
        }
        if (name === "logc3") {
            return v > 0.010591 ? 0.247190 * Math.log10(5.555556 * v + 0.052272) + 0.385537 : 5.367655 * v + 0.092809
        }
        if (name === "srgb") {
            return v <= 0.0031308 ? v * 12.92 : 1.055 * Math.pow(v, 1 / 2.4) - 0.055
        }
        return v
    }

    fragmentShader: Qt.resolvedUrl("KanteLutLayer.frag.qsb")
    Accessible.role: Accessible.Graphic
}
