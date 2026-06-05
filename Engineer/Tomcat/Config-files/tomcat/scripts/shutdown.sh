#!/bin/bash

instance_name=$1
TOMCAT_BASE=/tomcat
INSTANCE_BASE=$TOMCAT_BASE/multi-instances
CATALINA_HOME=$TOMCAT_BASE/tomcat_versions/apache-tomcat-11.0.14
CATALINA_BASE=$INSTANCE_BASE/$instance_name

export CATALINA_BASE CATALINA_HOME

# instans adı verilməyibsə xəbərdarlıq
if [ -z "$instance_name" ]; then
    echo "⚠️  İstifadə qaydası: $0 <instance_name>"
    exit 1
fi

# qovluq mövcuddursa söndür
if [ -d "$CATALINA_BASE" ]; then
    echo "🔻 Tomcat instansı bağlanır: $instance_name"
    $CATALINA_HOME/bin/shutdown.sh
    if [ $? -eq 0 ]; then
        echo "✅ $instance_name instansı uğurla bağlandı."
    else
        echo "❌ $instance_name instansını bağlamaq alınmadı!"
    fi
else
    echo "⚠️  Belə bir instans tapılmadı: $CATALINA_BASE"
    exit 1
fi

