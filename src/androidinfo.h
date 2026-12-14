#pragma once

#include <QObject>
#include <QString>
#include <QStringList>

class AndroidInfo : public QObject
{
    Q_OBJECT

public:
    explicit AndroidInfo(QObject *parent = nullptr);

    Q_INVOKABLE QString getProp(const QString &name) const;
    Q_INVOKABLE QString getFirstProp(const QStringList &names) const;

private:
    static QString readProp(const QString &name);
};
