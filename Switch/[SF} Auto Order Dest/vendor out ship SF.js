// Rob Carberry 12.16.2026

var template = [
    "WPM-PRT_FHS_FRAMES",
    "BBB_STAMP_ADD",
    "BBB_STAMP_FLIEN_REV",
    "BBB_STAMP_FLIEN",
    "BBB_STAMP_REFI",
    "BBB_STAMP_PIF",
    "BBB_STAMP_COPY"
];

function manualTrim(s) {
    return s.replace(/^\s+/, '').replace(/\s+$/, '');
}

var templatePD = job.getPrivateData("template_number");
templatePD = manualTrim((templatePD + "").toUpperCase());

var matchFound = false;

for (var i = 0; i < template.length; i++) {
    var entry = manualTrim((template[i] + "").toUpperCase());
    if (entry === templatePD) {
        matchFound = true;
        break;
    }
}
matchFound;
