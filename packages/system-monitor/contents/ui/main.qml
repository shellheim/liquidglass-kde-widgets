import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.ksysguard.sensors as Sensors
import "components"
import "widget"

PlasmoidItem {
    id: root
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation

    property var cpuHistory: []
    property var ramHistory: []

    MacOSColors {
        id: colors
        styleMode: plasmoid.configuration.styleMode
        autoStyle: plasmoid.configuration.autoStyle
        appearance: plasmoid.configuration.appearance
    }
    WidgetActions {
        id: commonActions
    }
    Plasmoid.contextualActions: commonActions.list

    Sensors.Sensor {
        id: cpuUsage
        sensorId: "cpu/all/usage"
        updateRateLimit: 1000
    }
    Sensors.Sensor {
        id: cpuFreq
        sensorId: "cpu/all/averageFrequency"
        updateRateLimit: 1000
    }
    Sensors.Sensor {
        id: cpuTemp
        sensorId: "cpu/all/maximumTemperature"
        updateRateLimit: 1000
    }
    Sensors.Sensor {
        id: gpuTemp
        sensorId: "gpu/gpu0/temperature"
        updateRateLimit: 1000
    }
    Sensors.Sensor {
        id: gpuFreq
        sensorId: "gpu/gpu0/coreFrequency"
        updateRateLimit: 1000
    }
    Sensors.Sensor {
        id: ramUsed
        sensorId: "memory/physical/used"
        updateRateLimit: 1000
    }
    Sensors.Sensor {
        id: ramTotal
        sensorId: "memory/physical/total"
        updateRateLimit: 5000
    }
    Sensors.Sensor {
        id: diskUsed
        sensorId: "disk/all/used"
        updateRateLimit: 10000
    }
    Sensors.Sensor {
        id: diskTotal
        sensorId: "disk/all/total"
        updateRateLimit: 10000
    }

    function percent(used, total) {
        return Number(total) > 0 && isFinite(Number(used)) ? Number(used) / Number(total) * 100 : null;
    }

    // Same shape the UI already reads. Frequencies: MHz -> GHz.
    readonly property var stats: ({
            cpu: {
                usage: cpuUsage.value,
                frequency: cpuFreq.value / 1000
            },
            gpu: {
                frequency: gpuFreq.value / 1000
            },
            temperature: {
                cpu: cpuTemp.value,
                gpu: gpuTemp.value
            },
            memory: {
                used: ramUsed.value,
                total: ramTotal.value,
                percent: percent(ramUsed.value, ramTotal.value)
            },
            disk: {
                used: diskUsed.value,
                total: diskTotal.value,
                percent: percent(diskUsed.value, diskTotal.value)
            }
        })

    function appendSample(source, value) {
        let a = source.slice();
        a.push(Math.max(0, Math.min(100, Number(value) || 0)));
        if (a.length > 60)
            a.shift();
        return a;
    }
    function fmt(value, digits) {
        return value === null || value === undefined || !isFinite(Number(value)) ? "—" : Number(value).toFixed(digits);
    }
    function gib(bytes) {
        return bytes === null || bytes === undefined ? "—" : (Number(bytes) / 1073741824).toFixed(1);
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: {
            root.cpuHistory = root.appendSample(root.cpuHistory, root.stats.cpu.usage);
            root.ramHistory = root.appendSample(root.ramHistory, root.stats.memory.percent);
        }
    }

    fullRepresentation: Item {
        id: full
        Layout.preferredWidth: 420
        Layout.preferredHeight: 280
        Layout.minimumWidth: 340
        Layout.minimumHeight: 260
        readonly property real s: Math.max(0.6, Math.min(width / 520, height / 380))

        LiquidGlass {
            anchors.fill: parent
            radius: plasmoid.configuration.cornerRadius
            roundness: plasmoid.configuration.roundnessX10 / 10
            refractThickness: plasmoid.configuration.refractThickness
            refractIOR: plasmoid.configuration.refractIORx100 / 100
            refractScale: plasmoid.configuration.refractScale
            tint: colors.glassTint
            tintAlpha: plasmoid.configuration.tintAlphaPct / 100
            chromaStrength: plasmoid.configuration.chromaStrengthPct / 100
            specStrength: plasmoid.configuration.specStrengthPct / 100
            blurRadius: plasmoid.configuration.blurRadiusPx
            blurAlgorithm: plasmoid.configuration.blurAlgorithm
            realtimeRefraction: plasmoid.configuration.realtimeRefraction
            fallbackOpacity: colors.glassFallbackOpacity
            solidMode: colors.isSolid
            solidColor: colors.solidBackground
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 22 * full.s
            spacing: 10 * full.s

            RowLayout {
                Layout.fillWidth: true
                spacing: 12 * full.s
                SystemIcon {
                    iconName: "monitor"
                    iconSet: colors.systemMonitorIconSet
                    iconSize: 44 * full.s
                }
                Text {
                    text: i18n("System Monitor")
                    color: colors.foreground
                    font.pixelSize: 21 * full.s
                    font.weight: Font.Medium
                    Layout.fillWidth: true
                }
            }
            Rectangle {
                Layout.fillWidth: true
                height: 1
                color: colors.separator
            }

            RowLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 14 * full.s
                ColumnLayout {
                    Layout.preferredWidth: 1
                    Layout.minimumWidth: 0
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    spacing: 4 * full.s
                    RowLayout {
                        SystemIcon {
                            iconName: "cpu"
                            iconSet: colors.systemMonitorIconSet
                            iconSize: 40 * full.s
                        }
                        ColumnLayout {
                            spacing: 0
                            Text {
                                text: i18n("CPU Usage")
                                color: colors.foreground
                                opacity: colors.systemMonitorSecondaryTextOpacity
                                font.pixelSize: 13 * full.s
                            }
                            Text {
                                text: i18nc("percentage", "%1%", fmt(root.stats.cpu ? root.stats.cpu.usage : null, 1))
                                color: colors.foreground
                                font.pixelSize: 25 * full.s
                            }
                        }
                    }
                    Sparkline {
                        Layout.minimumWidth: 0
                        clip: true
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        Layout.minimumHeight: 64 * full.s
                        values: root.cpuHistory
                        lineColor: colors.systemMonitorCpuGraph
                        fillColor: Qt.rgba(colors.systemMonitorCpuGraph.r, colors.systemMonitorCpuGraph.g, colors.systemMonitorCpuGraph.b, colors.systemMonitorGraphFillOpacity)
                        area: true
                    }
                }
                Rectangle {
                    Layout.fillHeight: true
                    width: 1
                    color: colors.separator
                }
                ColumnLayout {
                    Layout.preferredWidth: 1
                    Layout.minimumWidth: 0
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    spacing: 4 * full.s
                    RowLayout {
                        SystemIcon {
                            iconName: "ram"
                            iconSet: colors.systemMonitorIconSet
                            iconSize: 40 * full.s
                        }

                        ColumnLayout {
                            spacing: 0

                            Text {
                                text: i18n("RAM Usage")
                                color: colors.foreground
                                opacity: colors.systemMonitorSecondaryTextOpacity
                                font.pixelSize: 13 * full.s
                            }

                            RowLayout {
                                spacing: 4 * full.s

                                Text {
                                    text: gib(root.stats.memory ? root.stats.memory.used : null)
                                    color: colors.foreground
                                    font.pixelSize: 23 * full.s
                                    font.weight: Font.Medium
                                    Layout.alignment: Qt.AlignBaseline
                                }

                                Text {
                                    text: i18nc("memory size in gibibytes", "GiB / %1 GiB", gib(root.stats.memory ? root.stats.memory.total : null))
                                    color: colors.foreground
                                    opacity: colors.systemMonitorSecondaryTextOpacity
                                    font.pixelSize: 14 * full.s
                                    Layout.alignment: Qt.AlignBaseline
                                }
                            }
                        }
                    }
                    Sparkline {
                        Layout.minimumWidth: 0
                        clip: true
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        Layout.minimumHeight: 64 * full.s
                        values: root.ramHistory
                        lineColor: colors.systemMonitorMemoryGraph
                        fillColor: Qt.rgba(colors.systemMonitorMemoryGraph.r, colors.systemMonitorMemoryGraph.g, colors.systemMonitorMemoryGraph.b, colors.systemMonitorGraphFillOpacity)
                        area: true
                    }
                }
            }
            Rectangle {
                Layout.fillWidth: true
                height: 1
                color: colors.separator
            }

            RowLayout {
                Layout.fillWidth: true
                // free up space for CPU and RAM area graphs
                Layout.fillHeight: false
                spacing: 10 * full.s

                Metric {
                    Layout.fillWidth: true
                    Layout.preferredWidth: 0.90
                    Layout.minimumWidth: 0
                    s: full.s
                    iconName: "thermometer"
                    iconSet: colors.systemMonitorIconSet
                    title: i18n("CPU Temp")
                    value: root.stats.temperature ? i18nc("temperature in Celsius", "%1 °C", fmt(root.stats.temperature.cpu, 0)) : "—"
                    foreground: colors.foreground
                }
                Rectangle {
                    Layout.preferredWidth: 1
                    Layout.fillHeight: true
                    color: colors.separator
                }
                Metric {
                    Layout.fillWidth: true
                    Layout.preferredWidth: 1.20
                    Layout.minimumWidth: 0
                    s: full.s
                    iconName: "speedometer"
                    iconSet: colors.systemMonitorIconSet
                    title: i18n("CPU Frequency")
                    value: root.stats.cpu ? i18nc("frequency in gigahertz", "%1 GHz", fmt(root.stats.cpu.frequency, 2)) : "—"
                    foreground: colors.foreground
                }
                Rectangle {
                    Layout.preferredWidth: 1
                    Layout.fillHeight: true
                    color: colors.separator
                }
                Metric {
                    Layout.fillWidth: true
                    Layout.preferredWidth: 1
                    Layout.minimumWidth: 0
                    s: full.s
                    iconName: "disk"
                    iconSet: colors.systemMonitorIconSet
                    title: i18n("Storage")
                    value: root.stats.disk ? i18nc("percentage", "%1%", fmt(root.stats.disk.percent, 0)) : "—"
                    detail: root.stats.disk ? i18n("%1 / %2 GiB", gib(root.stats.disk.used), gib(root.stats.disk.total)) : ""
                    foreground: colors.foreground
                    showBar: true
                    progress: root.stats.disk ? root.stats.disk.percent / 100 : 0
                    progressColor: colors.actionGreen
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 1
                color: colors.separator
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 10 * full.s

                Metric {
                    Layout.fillWidth: true
                    Layout.preferredWidth: 0.90
                    Layout.minimumWidth: 0
                    s: full.s
                    iconName: "thermometer"
                    iconSet: colors.systemMonitorIconSet
                    title: i18n("GPU Temp")
                    value: root.stats.temperature ? i18nc("temperature in Celsius", "%1 °C", fmt(root.stats.temperature.gpu, 0)) : "—"
                    foreground: colors.foreground
                }
                Rectangle {
                    Layout.preferredWidth: 1
                    Layout.fillHeight: true
                    color: colors.separator
                }
                Metric {
                    Layout.fillWidth: true
                    Layout.preferredWidth: 1.20
                    Layout.minimumWidth: 0
                    s: full.s
                    iconName: "speedometer"
                    iconSet: colors.systemMonitorIconSet
                    title: i18n("GPU Frequency")
                    value: root.stats.gpu ? i18nc("frequency in gigahertz", "%1 GHz", fmt(root.stats.gpu.frequency, 2)) : "—"
                    foreground: colors.foreground
                }
                // Empty third column keeps both rows aligned
                Item {
                    Layout.fillWidth: true
                    Layout.preferredWidth: 1
                    Layout.minimumWidth: 0
                }
                Item {
                    Layout.preferredWidth: 1
                }
            }
        }
    }
}
