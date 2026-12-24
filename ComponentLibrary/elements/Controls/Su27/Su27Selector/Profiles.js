.pragma library
.import "BoardProfiles.js" as Boards
.import "CadProfiles.js" as Cad

function range(first, last) {
    var result = []
    for (var i = first; i <= last; ++i) result.push(String(i))
    return result
}

// Index is always the native hardware value minus the profile minimum.
var profiles = {
    deltaH: {
        label: "ΔH · tbl_purdeltah",
        // 1LeftBort.swf: hardware codes reverse Flash's detent indices.
        // The artwork is upright before the panel's 90° installation rotation.
        angles: [-60, -30, 0, 30, 60, 90, 120, 150, 180, 210, 240],
        artwork: "_parts/_art/deltaH/"
    },
    radarMode: {
        label: "Left · tbl_purmode",
        angles: [-150, -120, -90, -60, -30, 0, 30],
        artwork: "_parts/_art/purModeOriginal/"
    },
    guidance: {
        label: "Right · tbl_tks_mode",
        angles: [-30, 0, 30, 60],
        artwork: "_parts/_art/tksModeOriginal/"
    },
    literaRls: { labels: range(0, 5), start: -120, end: 120, handle: "bar", scaleArtworkRatio: 0.77 },
    litera27: { labels: range(0, 9), start: -150, end: 150, handle: "bar" },
    radarProgram: { labels: range(0, 4), start: -100, end: 100, handle: "bar" },
    radarRangeMode: { labels: ["ОТКЛ", "КАБР", "ГРУППА", "ОДИН"], start: -90, end: 90, handle: "bar" },
    aimWave: { labels: range(1, 40), minimum: 1, start: -165, end: 165, handle: "bar", labelEvery: 5 },
    aimCode: { labels: range(1, 20), minimum: 1, start: -150, end: 150, handle: "bar", labelEvery: 2 },
    aimCarry: { labels: range(1, 8), minimum: 1, start: -140, end: 140, handle: "bar" },
    fuelType: { labels: ["ТС1", "РТ", "ТС"], start: -55, end: 55, handle: "arrow" },
    fuelMode: { labels: ["АВТ", "РУЧ", "ОТКЛ", "I", "II", "-"], start: -125, end: 125, handle: "arrow" },
    identificationKd: {
        labels: [{ ru: "АВТ", en: "AUTO" }, { ru: "КД", en: "KD" }, "±15", { ru: "КП", en: "KP" }],
        start: -65, end: 65, handle: "arrow"
    },
    identificationReply: {
        labels: [{ ru: "ГОТОВ", en: "READY" }, { ru: "РСП", en: "GCA" },
                 { ru: "УВД", en: "ATC" }, { ru: "УВД-М", en: "ATC-I" },
                 { ru: "П-35", en: "P-35" }, { ru: "БАН", en: "BAN" }],
        start: -110, end: 110, handle: "arrow"
    },
    highCode: { labels: ["III-2", "III-1", "II", "I"], start: 65, end: -65, handle: "diamond" },
    pn187Program: { labels: ["ПРОГР", "НАВ", "ПОС", "ВСТР", "ИЗМ-РЕТР", "РЕТР", "ИЗМ"], start: -130, end: 130, handle: "arrow" },
    // Axis at the intersection of the radial marks in the finished CAD scale.
    pn184Channels: { labels: ["1", "2", "3", "4", "5", "6", "7", "8", "ППН"],
        start: -140, end: 140, handle: "arrow", scaleAxis: [0.562880, 0.494342] },
    warningMode: { labels: range(1, 9), start: -135, end: 135, handle: "paddle" },
    heater: { labels: ["ОТКЛ", "30%", "100%", "ПРОБЛ", "60%"], angles: [0, 45, 135, 180, 90], handle: "arrow" },
    voltageTest: {
        labels: [{ ru: "ОТКЛ", en: "OFF" }, { ru: "ЛЕВ", en: "LEFT" }, { ru: "ПРАВ", en: "RIGHT" }],
        angles: [-60, 0, 60], handle: "arrow"
    },
    cockpitHeating: { labels: ["ОТКЛ", "АВТОМАТ", "ГОРЯЧ", "ХОЛОД"], start: -90, end: 90, handle: "arrow" },
    cabinTemperature: {
        label: "Cabin temperature · 15–25 °C",
        minimum: 15,
        layout: { width: 72, height: 72, centerX: 36, centerY: 36 },
        start: -150,
        end: 150,
        labels: range(15, 25),
        scaleSource: "_parts/_cad/cabinTemperature.svg",
        scaleLegends: range(15, 25).map(function(text, index) {
            const angle = (-150 + index * 30) * Math.PI / 180
            const radius = 25.5 / 72
            return {
                text: text,
                bounds: [0.43 + radius * Math.sin(angle), 0.435 - radius * Math.cos(angle), 0.14, 0.13],
                color: "#eae6db"
            }
        }).concat([{ text: "°C", bounds: [0.425, 0.801, 0.15, 0.13], color: "#eae6db" }]),
        handle: "arrow"
    },
    intervalCad: {
        label: "Интервал · правый борт",
        layout: { width: 73, height: 77, centerX: 37, centerY: 34 },
        angles: [-139, -120, -59, -31, 0, 33, 60, 90, 121],
        positions: [{ key: "su27.scale.off" }, "1СД", "1", "2", "3", "—", "1", "2", "3"],
        scaleSource: "_parts/_cad/intervalCad.svg",
        scaleLegends: [
            { key: "su27.scale.off", bounds: [0.06164, 0.74026, 0.31507, 0.12987], color: "#eae6db" },
            { text: "1СД", bounds: [0.03425, 0.63636, 0.23288, 0.12987], color: "#eae6db" },
            { text: "1", bounds: [0.11644, 0.21429, 0.09589, 0.11688], color: "#eae6db" },
            { text: "2", bounds: [0.25342, 0.04545, 0.09589, 0.11688], color: "#eae6db" },
            { text: "3", bounds: [0.45890, 0.01948, 0.09589, 0.11688], color: "#eae6db" },
            { text: "1", bounds: [0.82877, 0.21429, 0.09589, 0.11688], color: "#eae6db" },
            { text: "2", bounds: [0.88356, 0.38312, 0.09589, 0.11688], color: "#eae6db" },
            { text: "3", bounds: [0.84247, 0.59091, 0.09589, 0.11688], color: "#eae6db" }
        ],
        handle: "bar"
    },
    salvoCad: {
        label: "Залп · правый борт",
        layout: { width: 66, height: 70, centerX: 42, centerY: 32 },
        angles: [-147, -120, -90, -60],
        positions: [{ key: "su27.scale.off" }, "1", "2", "4"],
        scaleSource: "_parts/_cad/salvoCad.svg",
        scaleLegends: [
            { key: "su27.scale.off", bounds: [0.14394, 0.81429, 0.34848, 0.14286], color: "#eae6db" },
            { text: "1", bounds: [0.12879, 0.67857, 0.10606, 0.12857], color: "#eae6db" },
            { text: "2", bounds: [0.08333, 0.40714, 0.10606, 0.12857], color: "#eae6db" },
            { text: "4", bounds: [0.12879, 0.19286, 0.10606, 0.12857], color: "#eae6db" }
        ],
        handle: "bar"
    },
    identificationCheckCad: {
        label: "AUTO · CC · ±15 · FC",
        layout: { width: 77, height: 47, centerX: 50, centerY: 34 },
        angles: [-90, -60, -31, 19],
        positions: [{ key: "su27.scale.automatic" }, { key: "su27.scale.identificationCc" },
                    "±15", { key: "su27.scale.identificationFc" }],
        scaleSource: "_parts/_cad/identificationCheckCad.svg",
        scaleLegends: [
            { key: "su27.scale.automatic", bounds: [0.04545, 0.61702, 0.32468, 0.21277], color: "#eae6db" },
            { key: "su27.scale.identificationCc", bounds: [0.16883, 0.35106, 0.20779, 0.19149], color: "#eae6db" },
            { text: "±15", bounds: [0.29870, 0.10638, 0.23377, 0.21277], color: "#eae6db" },
            { key: "su27.scale.identificationFc", bounds: [0.66234, 0.11702, 0.18182, 0.19149], color: "#eae6db" }
        ],
        handle: "paddle"
    },
    sduTestCad: {
        label: "Проверка СДУ · 15 / 13 / 10 / 5 / 3",
        layout: { width: 82, height: 73, centerX: 41, centerY: 36 },
        angles: [-61, -113, 180, 114, 58],
        positions: ["15", "13", "10", "5", "3"],
        scaleSource: "_parts/_cad/sduTestCad.svg",
        scaleLegends: [
            { text: "15", bounds: [0.04268, 0.19863, 0.15854, 0.12329], color: "#eae6db" },
            { text: "13", bounds: [0.04268, 0.63699, 0.15854, 0.12329], color: "#eae6db" },
            { text: "10", bounds: [0.42073, 0.84247, 0.15854, 0.12329], color: "#eae6db" },
            { text: "5", bounds: [0.77439, 0.63699, 0.10976, 0.12329], color: "#eae6db" },
            { text: "3", bounds: [0.77439, 0.19863, 0.10976, 0.12329], color: "#eae6db" }
        ],
        handle: "bar"
    },
    highCodeCad: {
        label: "Высокий · правый борт",
        layout: { width: 66, height: 57, centerX: 36, centerY: 38 },
        angles: [57, 26, -42, -66],
        positions: ["III-2", "III-1", "II", "I"],
        scaleSource: "_parts/_cad/highCodeCad.svg",
        scaleLegends: [
            { text: "I", bounds: [0.1515, 0.2456, 0.0909, 0.1579], color: "#eae6db" },
            { text: "II", bounds: [0.3182, 0.1053, 0.1212, 0.1579], color: "#eae6db" },
            { text: "III-1", bounds: [0.5455, 0.0965, 0.2727, 0.1579], color: "#eae6db" },
            { text: "III-2", bounds: [0.7121, 0.2544, 0.2727, 0.1579], color: "#eae6db" }
        ],
        handle: "paddle"
    },
    stabilizerCheckCad: {
        label: "Контроль стабилизатора · правый борт",
        layout: { width: 64, height: 61, centerX: 34, centerY: 39 },
        angles: [-60, 0, 60],
        positions: [{ key: "su27.scale.off" }, { key: "su27.scale.voltageLeft" },
                    { key: "su27.scale.voltageRight" }],
        scaleSource: "_parts/_cad/stabilizerCheckCad.svg",
        scaleLegends: [
            { key: "su27.scale.off", bounds: [0.0352, 0.1680, 0.2969, 0.1475], color: "#eae6db" },
            { key: "su27.scale.voltageLeft", bounds: [0.4063, 0.0738, 0.2500, 0.1475], color: "#eae6db" },
            { key: "su27.scale.voltageRight", bounds: [0.7031, 0.1680, 0.2813, 0.1475], color: "#eae6db" }
        ],
        handle: "paddle"
    },
    training: {
        label: "TRAIN · Су-30",
        layout: { width: 106, height: 138, centerX: 66, centerY: 91 },
        angles: [[35.5, 110], [31, 90], [33, 71.5], [47.5, 55.5], [66.5, 48.5]].map(function(point) {
            return Math.atan2(point[0] - 66, 91 - point[1]) * 180 / Math.PI
        }),
        positions: [{ key: "su27.center.trainSingle" }, { key: "su27.center.trainPart" }, "0.1", "0.2", "0.4"],
        scaleSource: "../../Su30/Su30TrainSelector/_parts/scale.svg",
        scaleLegends: [
            { key: "su27.center.train", bounds: [0.18, 0.014, 0.49, 0.101], color: "#e0e5df" },
            { key: "su27.center.trainPart", bounds: [0.00, 0.521, 0.29, 0.100], color: "#e0e5df" },
            { key: "su27.center.trainSingle", bounds: [0.073, 0.846, 0.30, 0.100], color: "#e0e5df" }
        ],
        handle: "training"
    },
    targetType: {
        label: "TARGET TYPE · Су-30",
        layout: { width: 92.7, height: 92.9, centerX: 46.35, centerY: 53 },
        angles: [-151.34017782851353, 0, 151.34017782851353],
        positions: [{ key: "su27.center.targetSmall" }, { key: "su27.center.targetMedium" },
                    { key: "su27.center.targetLarge" }],
        scaleSource: "../../Su30/Su30TargetType/scale.svg",
        scaleLegends: [
            { key: "su27.center.targetType", bounds: [0.10, 0.00, 0.80, 0.109], bold: true },
            { key: "su27.center.targetSmall", bounds: [0.18, 0.765, 0.11, 0.101], bold: true },
            { key: "su27.center.targetMedium", bounds: [0.445, 0.125, 0.11, 0.101], bold: true },
            { key: "su27.center.targetLarge", bounds: [0.71, 0.765, 0.11, 0.101], bold: true }
        ],
        handle: "targetType"
    },
    gain: {
        label: "AMPLFCN HDF",
        layout: { width: 92.7, height: 92.9, centerX: 36, centerY: 53 },
        angles: [-143.88065915052024, -34.6079454105833, 33.66468171483053,
                 87.49099180556927, 106.52674504266514, 126.58007006028659, 147.4468004471465],
        positions: ["0.4", "0.5", "0.6", "0.7", "0.8", "0.9", "1.0"],
        scaleSource: "../../Other/TpGain/_parts/scale.svg",
        scaleLegends: [{ key: "su27.center.gain", bounds: [0.042, 0.012, 0.82, 0.113],
                         bold: true, alignLeft: true }],
        handle: "targetType"
    }
}

Object.assign(profiles, Boards.profiles)
profiles.pn187Program.artwork = profiles.navModeOriginal.artwork
profiles.pn184Channels.artwork = profiles.arkSource.artwork
profiles.radarRangeMode.artwork = profiles.sauIndication.artwork
var literaProfiles = ["literaRls", "litera27", "radarProgram"]
literaProfiles.forEach(function(key) {
    profiles[key].artwork = profiles.deltaH.artwork
})

var defaultHandles = {
    deltaH: ["deltaH", "radarMode", "literaRls", "litera27", "radarProgram"],
    sau: ["sauIndication", "sduMode", "radarRangeMode", "arkSource", "pn184Channels",
          "pn188Range", "pn188Mach", "sroSource"],
    guidance: ["guidance", "leader", "srzoSource"],
    countermeasures: ["intervalLtc", "salvoLtc"],
    navigation: ["navModeOriginal", "pn187Program"],
    radio: ["radioChannel"],
    warning: ["warningType"],
    emission: ["emissionSource"]
}
Object.keys(defaultHandles).forEach(function(handle) {
    for (var key of defaultHandles[handle])
        profiles[key].handle = handle
})

Object.keys(Cad.angles).forEach(function(key) {
    profiles[key].cadScale = "_parts/_cad/" + key + ".svg"
    profiles[key].scaleLegends = Cad.legends[key] || []
    profiles[key].angles = Cad.angles[key]
})

// These controls display their selection on the drum above the handle.
var drumProfiles = ["aimWave", "aimCode", "aimCarry"]
drumProfiles.forEach(function(key) {
    profiles[key].scaleMarks = false
    profiles[key].drumOnly = true
})
profiles.radioChannel.drumOnly = true

// Keep the profile keys used by scenes saved with the first import.
var legacyProfiles = { purModeOriginal: "radarMode", tksModeOriginal: "guidance" }
Object.keys(legacyProfiles).forEach(function(key) {
    profiles[key] = profiles[legacyProfiles[key]]
})

function anglesFor(profile) {
    if (profile.angles) return profile.angles
    var result = []
    for (var i = 0; i < profile.labels.length; ++i)
        result.push(profile.start + i * (profile.end - profile.start) / Math.max(1, profile.labels.length - 1))
    return result
}

function choices(currentProfile) {
    return Object.keys(profiles).filter(function(name) {
        const profile = profiles[name]
        return name === currentProfile || (!legacyProfiles[name] && !profile.drumOnly
                && (!profile.artwork || profile.cadScale || name === "intervalLtc" || name === "salvoLtc"))
    }).map(function(name) {
        var profile = profiles[name]
        var label = Cad.names[name] || profile.label || name
        var sourceName = Cad.names[name] && profile.label ? profile.label.split(" · ").pop() : ""
        return { label: sourceName ? label + " · " + sourceName : label, value: name }
    })
}
