// Kova OS - real system monitoring for the System Monitor application and
// the desktop widgets. All values come from the kernel's /proc interface;
// the root can be redirected for tests.
//
// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: Kova OS contributors

#pragma once

#include <QAbstractListModel>
#include <QObject>
#include <QQmlEngine>
#include <QTimer>

namespace Kova {

class ProcessListModel;

class SystemDataProvider : public QObject {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(double cpuPercent READ cpuPercent NOTIFY updated)
    Q_PROPERTY(double memoryPercent READ memoryPercent NOTIFY updated)
    Q_PROPERTY(qulonglong memoryUsedMb READ memoryUsedMb NOTIFY updated)
    Q_PROPERTY(qulonglong memoryTotalMb READ memoryTotalMb NOTIFY updated)
    Q_PROPERTY(double diskPercent READ diskPercent NOTIFY updated)
    Q_PROPERTY(qulonglong diskUsedGb READ diskUsedGb NOTIFY updated)
    Q_PROPERTY(qulonglong diskTotalGb READ diskTotalGb NOTIFY updated)
    Q_PROPERTY(double networkDownKb READ networkDownKb NOTIFY updated)
    Q_PROPERTY(double networkUpKb READ networkUpKb NOTIFY updated)
    Q_PROPERTY(QString cpuModel READ cpuModel CONSTANT)
    Q_PROPERTY(QString kernelVersion READ kernelVersion CONSTANT)
    Q_PROPERTY(QString hostname READ hostname CONSTANT)
    Q_PROPERTY(QString uptimeText READ uptimeText NOTIFY updated)
    Q_PROPERTY(int processCount READ processCount NOTIFY updated)
    Q_PROPERTY(ProcessListModel* processes READ processes CONSTANT)

public:
    explicit SystemDataProvider(QObject* parent = nullptr);

    static QObject* create(QQmlEngine* engine, QJSEngine* scriptEngine);

    double cpuPercent() const { return m_cpuPercent; }
    double memoryPercent() const { return m_memoryPercent; }
    qulonglong memoryUsedMb() const { return m_memoryUsedMb; }
    qulonglong memoryTotalMb() const { return m_memoryTotalMb; }
    double diskPercent() const { return m_diskPercent; }
    qulonglong diskUsedGb() const { return m_diskUsedGb; }
    qulonglong diskTotalGb() const { return m_diskTotalGb; }
    double networkDownKb() const { return m_networkDownKb; }
    double networkUpKb() const { return m_networkUpKb; }
    QString cpuModel() const { return m_cpuModel; }
    QString kernelVersion() const { return m_kernelVersion; }
    QString hostname() const { return m_hostname; }
    QString uptimeText() const { return m_uptimeText; }
    int processCount() const { return m_processCount; }
    ProcessListModel* processes() { return m_processes; }

    //! Redirects /proc for tests. Call refresh() afterwards.
    void setProcRoot(const QString& path);
    //! Reads one sample; called by the internal timer and by tests.
    void refresh();

private:
    QString m_procRoot;
    QTimer m_timer;
    qulonglong m_lastCpuTicks = 0;
    qulonglong m_lastIdleTicks = 0;
    qulonglong m_lastNetworkRx = 0;
    qulonglong m_lastNetworkTx = 0;
    bool m_haveLastSample = false;
    double m_cpuPercent = 0;
    double m_memoryPercent = 0;
    qulonglong m_memoryUsedMb = 0;
    qulonglong m_memoryTotalMb = 0;
    double m_diskPercent = 0;
    qulonglong m_diskUsedGb = 0;
    qulonglong m_diskTotalGb = 0;
    double m_networkDownKb = 0;
    double m_networkUpKb = 0;
    QString m_cpuModel;
    QString m_kernelVersion;
    QString m_hostname;
    QString m_uptimeText;
    int m_processCount = 0;
    ProcessListModel* m_processes = nullptr;
    QHash<int, qulonglong> m_processTicks;
    QHash<int, QString> m_processNames;

Q_SIGNALS:
    void updated();
};

//! The processes with the highest CPU time, for the System Monitor list.
class ProcessListModel : public QAbstractListModel {
    Q_OBJECT
    QML_ELEMENT

public:
    enum Roles { PidRole = Qt::UserRole + 1, NameRole, CpuPercentRole, MemoryMbRole };

    explicit ProcessListModel(QObject* parent = nullptr);

    int rowCount(const QModelIndex& parent = QModelIndex()) const override;
    QVariant data(const QModelIndex& index, int role) const override;
    QHash<int, QByteArray> roleNames() const override;

    struct Process {
        int pid = 0;
        QString name;
        double cpuPercent = 0;
        double memoryMb = 0;
    };

    //! Replaces the list with the top `limit` processes by CPU time.
    void setProcesses(const QList<Process>& processes);

private:
    QList<Process> m_processes;
};

}  // namespace Kova
