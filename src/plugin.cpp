#include "androidinfo.h"
#include <QQmlExtensionPlugin>
#include <qqml.h>

class VerdandiBrandingPlugin : public QQmlExtensionPlugin {
    Q_OBJECT
    Q_PLUGIN_METADATA(IID QQmlExtensionInterface_iid)

public:
    void registerTypes(const char *uri) override {
        Q_ASSERT(QLatin1String(uri) == QLatin1String("com.verdanditeam.branding"));
        qmlRegisterType<AndroidInfo>(uri, 1, 0, "AndroidInfo");
    }
};

#include "plugin.moc"
