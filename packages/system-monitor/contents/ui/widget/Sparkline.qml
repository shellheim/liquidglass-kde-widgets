import QtQuick

Canvas {
    id: root
    property var values: []
    required property color lineColor
    required property color fillColor 
    property bool area: false
    property real lineWidth: 2.5

    onValuesChanged: requestPaint()
    onFillColorChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()

    onPaint: {
        const ctx = getContext("2d");
        ctx.clearRect(0, 0, width, height);
        if (!values || values.length < 2 || width <= 0 || height <= 0)
            return;
        const maxV = Math.max(100, ...values);
        const minV = Math.min(0, ...values);
        const span = Math.max(1, maxV - minV);
        const pts = [];
        for (let i = 0; i < values.length; ++i) {
            pts.push({
                x: i * width / (values.length - 1),
                y: height - ((values[i] - minV) / span) * (height * 0.82) - height * 0.08
            });
        }
        if (area) {
            ctx.beginPath();
            ctx.moveTo(pts[0].x, height);
            for (let p of pts)
                ctx.lineTo(p.x, p.y);
            ctx.lineTo(pts[pts.length - 1].x, height);
            ctx.closePath();
            // Fade from the highest point of the line down to nothing
            const top = Math.min(...pts.map(p => p.y));
            const fade = ctx.createLinearGradient(0, top, 0, height);
            fade.addColorStop(0, fillColor);
            fade.addColorStop(1, Qt.rgba(fillColor.r, fillColor.g, fillColor.b, 0));
            ctx.fillStyle = fade;
            ctx.fill();
        }
        ctx.beginPath();
        ctx.moveTo(pts[0].x, pts[0].y);
        for (let p of pts)
            ctx.lineTo(p.x, p.y);
        ctx.strokeStyle = lineColor;
        ctx.lineWidth = lineWidth;
        ctx.lineJoin = "round";
        ctx.lineCap = "round";
        ctx.stroke();
    }
}
