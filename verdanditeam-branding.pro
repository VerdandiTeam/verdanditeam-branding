TARGET = verdandibrandingplugin
TEMPLATE = lib
CONFIG += plugin c++11

QT += qml quick

HEADERS += \
    src/androidinfo.h

SOURCES += \
    src/androidinfo.cpp \
    src/plugin.cpp

qmldir.files = src/qmldir
qmldir.path = $$[QT_INSTALL_QML]/com/verdanditeam/branding

target.path = $$[QT_INSTALL_QML]/com/verdanditeam/branding

INSTALLS += target qmldir
