// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: Kova OS contributors

#include "systemdataprovider.h"

#include <sys/statvfs.h>
#include <unistd.h>

#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QFileSystemWatcher>
#include <QQmlEngine>
#include <QTextStream>

namespace Kova {

namespace {

constexpr int kRefreshIntervalMs = 1000;
constexpr int kTopProcesses = 12;

QString readFileText(const QString& path) {
    QFile file(path);
    if (!file.open(QIODevice::ReadOnly | QIODevice::Text))
        return {};
    return QString::fromUtf8(file.readAll());
}

}  // namespace

SystemDataProvider::SystemDataProvider(QObject* parent)
    : QObject(parent), m_processes(new ProcessListModel(this)) {
    m_procRoot = QStringLiteral("/proc");
    m_cpuModel = readFileText(QStringLiteral("/proc/cpuinfo"));
    for (const QString& line : m_cpuModel.split(u'\n')) {
        if (line.startsWith(QStringLiteral("model name"))) {
            m_cpuModel = line.section(u':', 1).trimmed();
            break;
        }
    }
    m_kernelVersion = readFileText(QStringLiteral("/proc/sys/kernel/osrelease")).trimmed();
    m_hostname = readFileText(QStringLiteral("/proc/sys/kernel/hostname")).trimmed();

    m_timer.setInterval(kRefreshIntervalMs);
    connect(&m_timer, &QTimer::timeout, this, &SystemDataProvider::refresh);
    refresh();
    m_timer.start();
}

QObject* SystemDataProvider::create(QQmlEngine* engine, QJSEngine* scriptEngine) {
    Q_UNUSED(scriptEngine)
    QObject* provider = new SystemDataProvider(engine);
    QQmlEngine::setObjectOwnership(provider, QQmlEngine::CppOwnership);
    return provider;
}

void SystemDataProvider::setProcRoot(const QString& path) {
    m_procRoot = path;
    m_haveLastSample = false;
    m_processTicks.clear();
    m_processNames.clear();
}

void SystemDataProvider::refresh() {
    // ---- CPU ---------------------------------------------------------------
    // First line of /proc/stat: user nice system idle iowait irq softirq ...
    const QString stat = readFileText(m_procRoot + QStringLiteral("/stat"));
    qulonglong totalTicks = 0;
    if (!stat.isEmpty()) {
        const QString cpu = stat.section(u'\n', 0, 0);
        const QStringList fields = cpu.section(u' ', 1).split(u' ', Qt::SkipEmptyParts);
        for (const QString& field : fields) totalTicks += field.toULongLong();
        const qulonglong idleTicks = fields.value(3).toULongLong() + fields.value(4).toULongLong();
        if (m_haveLastSample && totalTicks > m_lastCpuTicks) {
            const qulonglong delta = totalTicks - m_lastCpuTicks;
            const qulonglong idleDelta = idleTicks >= m_lastIdleTicks ? idleTicks - m_lastIdleTicks : 0;
            m_cpuPercent = delta > 0 ? qBound(0.0, (delta - idleDelta) * 100.0 / delta, 100.0) : 0;
        }
        m_lastCpuTicks = totalTicks;
        m_lastIdleTicks = idleTicks;
    }

    // ---- Memory --------------------------------------------------------------
    // All values are in kB.
    const QString meminfo = readFileText(m_procRoot + QStringLiteral("/meminfo"));
    qulonglong memTotalKb = 0;
    qulonglong memAvailableKb = 0;
    for (const QString& line : meminfo.split(u'\n')) {
        if (line.startsWith(QStringLiteral("MemTotal:")))
            memTotalKb = line.section(u':', 1).simplified().split(u' ').first().toULongLong();
        else if (line.startsWith(QStringLiteral("MemAvailable:")))
            memAvailableKb = line.section(u':', 1).simplified().split(u' ').first().toULongLong();
    }
    m_memoryTotalMb = memTotalKb / 1024;
    m_memoryUsedMb = (memTotalKb - memAvailableKb) / 1024;
    m_memoryPercent =
        memTotalKb > 0 ? qBound(0.0, (memTotalKb - memAvailableKb) * 100.0 / memTotalKb, 100.0) : 0;

    // ---- Disk (root filesystem) ------------------------------------------------
    struct statvfs fs;
    const QByteArray root = (m_procRoot == QStringLiteral("/proc")) ? QByteArray("/") : m_procRoot.toUtf8();
    if (::statvfs(root.constData(), &fs) == 0 && fs.f_blocks > 0) {
        m_diskTotalGb = static_cast<qulonglong>(fs.f_blocks * fs.f_frsize) >> 30;
        m_diskUsedGb = static_cast<qulonglong>((fs.f_blocks - fs.f_bfree) * fs.f_frsize) >> 30;
        m_diskPercent = qBound(0.0, (fs.f_blocks - fs.f_bfree) * 100.0 / fs.f_blocks, 100.0);
    }

    // ---- Network ---------------------------------------------------------------
    // Sum the receive/transmit byte counters of every non-loopback interface.
    const QString netDev = readFileText(m_procRoot + QStringLiteral("/net/dev"));
    qulonglong rx = 0;
    qulonglong tx = 0;
    for (const QString& line : netDev.split(u'\n')) {
        const int colon = line.indexOf(u':');
        if (colon < 0 || line.simplified().startsWith(QStringLiteral("lo:")))
            continue;
        const QStringList fields = line.mid(colon + 1).simplified().split(u' ');
        rx += fields.value(0).toULongLong();
        tx += fields.value(8).toULongLong();
    }
    if (m_haveLastSample) {
        m_networkDownKb = rx >= m_lastNetworkRx ? (rx - m_lastNetworkRx) / 1024.0 : 0;
        m_networkUpKb = tx >= m_lastNetworkTx ? (tx - m_lastNetworkTx) / 1024.0 : 0;
    }
    m_lastNetworkRx = rx;
    m_lastNetworkTx = tx;

    // ---- Uptime ------------------------------------------------------------------
    const QString uptimeRaw = readFileText(m_procRoot + QStringLiteral("/uptime"));
    const qulonglong uptimeSec =
        uptimeRaw.isEmpty() ? 0 : uptimeRaw.section(u' ', 0, 0).simplified().toULongLong();
    const int days = static_cast<int>(uptimeSec / 86400);
    const QTime rest = QTime(0, 0).addSecs(static_cast<int>(uptimeSec % 86400));
    m_uptimeText = days > 0 ? QStringLiteral("%1d %2h %3m").arg(days).arg(rest.hour()).arg(rest.minute())
                            : QStringLiteral("%1h %2m").arg(rest.hour()).arg(rest.minute());

    // ---- Processes ------------------------------------------------------------------
    QList<ProcessListModel::Process> processes;
    const QDir procDir(m_procRoot);
    int count = 0;
    const QStringList numericDirs = procDir.entryList(QDir::Dirs | QDir::NoDotAndDotDot);
    QHash<int, qulonglong> currentTicks;
    QHash<int, QString> currentNames;
    for (const QString& entry : numericDirs) {
        bool numeric = false;
        const int pid = entry.toInt(&numeric);
        if (!numeric)
            continue;
        ++count;
        const QString statFile = procDir.filePath(entry + QStringLiteral("/stat"));
        const QString raw = readFileText(statFile);
        if (raw.isEmpty())
            continue;
        // The process name is in parentheses and may contain spaces; split
        // after the closing parenthesis instead of on whitespace.
        const int open = raw.indexOf(u'(');
        const int close = raw.lastIndexOf(u')');
        if (open < 0 || close < 0)
            continue;
        const QString name = raw.mid(open + 1, close - open - 1);
        const QStringList tail = raw.mid(close + 2).simplified().split(u' ');
        // After the name: state(0) ppid(1) ... utime(11) stime(12) ... rss(20) * page size
        const qulonglong utime = tail.value(11).toULongLong();
        const qulonglong stime = tail.value(12).toULongLong();
        const qulonglong rssPages = tail.value(20).toULongLong();
        currentTicks[pid] = utime + stime;
        currentNames[pid] = name;
        const qulonglong totalTicks = currentTicks[pid];
        const qulonglong previous = m_processTicks.contains(pid) ? m_processTicks.value(pid) : totalTicks;
        // CPU share since the last sample, normalised over the CPU delta.
        const qulonglong tickDelta = m_haveLastSample && totalTicks >= previous && totalTicks > m_lastCpuTicks
                                         ? totalTicks - previous
                                         : 0;
        const double cpu =
            m_haveLastSample && totalTicks > m_lastCpuTicks
                ? qBound(0.0, tickDelta * 100.0 / qMax<qulonglong>(1, totalTicks - m_lastCpuTicks), 100.0)
                : 0.0;
        processes.append(
            {pid, name, cpu, static_cast<double>(rssPages) * ::sysconf(_SC_PAGESIZE) / (1024.0 * 1024.0)});
    }
    m_processCount = count;
    m_processTicks = currentTicks;
    m_processNames = currentNames;

    std::sort(processes.begin(), processes.end(),
              [](const ProcessListModel::Process& a, const ProcessListModel::Process& b) {
                  return a.cpuPercent > b.cpuPercent ||
                         (a.cpuPercent == b.cpuPercent && a.memoryMb > b.memoryMb);
              });
    if (processes.size() > kTopProcesses)
        processes.resize(kTopProcesses);
    m_processes->setProcesses(processes);

    if (!m_haveLastSample)
        m_haveLastSample = true;
    Q_EMIT updated();
}

// ---- ProcessListModel -------------------------------------------------------

ProcessListModel::ProcessListModel(QObject* parent) : QAbstractListModel(parent) {}

int ProcessListModel::rowCount(const QModelIndex& parent) const {
    return parent.isValid() ? 0 : m_processes.size();
}

QHash<int, QByteArray> ProcessListModel::roleNames() const {
    return {{PidRole, QByteArrayLiteral("pid")},
            {NameRole, QByteArrayLiteral("name")},
            {CpuPercentRole, QByteArrayLiteral("cpuPercent")},
            {MemoryMbRole, QByteArrayLiteral("memoryMb")}};
}

QVariant ProcessListModel::data(const QModelIndex& index, int role) const {
    if (!index.isValid() || index.row() < 0 || index.row() >= m_processes.size())
        return {};
    const Process& process = m_processes.at(index.row());
    switch (role) {
        case PidRole:
            return process.pid;
        case NameRole:
            return process.name;
        case CpuPercentRole:
            return process.cpuPercent;
        case MemoryMbRole:
            return process.memoryMb;
        default:
            return {};
    }
}

void ProcessListModel::setProcesses(const QList<Process>& processes) {
    beginResetModel();
    m_processes = processes;
    endResetModel();
}

}  // namespace Kova
