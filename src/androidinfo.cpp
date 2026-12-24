#include "androidinfo.h"
#include <QProcess>
#include <QStringList>

AndroidInfo::AndroidInfo(QObject *parent) : QObject(parent) {
}

QString AndroidInfo::getProp(const QString &name) const {
    return readProp(name);
}

QString AndroidInfo::getFirstProp(const QStringList &names) const {
    for (const QString &name : names) {
        const QString val = readProp(name);
        if (!val.isEmpty()) {
            return val;
        }
    }
    return QString();
}

QString AndroidInfo::readProp(const QString &name) {
    const QString trimmedName = name.trimmed();
    if (trimmedName.isEmpty()) {
        return QString();
    }

    QProcess proc;
    proc.start(QStringLiteral("/system/bin/getprop"), QStringList() << trimmedName);
    if (!proc.waitForFinished(5000)) {
        proc.kill();
        proc.waitForFinished(1000);
        return QString();
    }
    if (proc.error() == QProcess::FailedToStart) {
        return QString();
    }

    const QStringList lines = QString::fromLocal8Bit(proc.readAllStandardOutput()).split(QLatin1Char('\n'));
    for (const QString &line : lines) {
        const QString trimmed = line.trimmed();
        if (!trimmed.isEmpty()) {
            return trimmed;
        }
    }

    return QString();
}
