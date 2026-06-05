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

# qovluq yoxdursa çıx
if [ ! -d "$CATALINA_BASE" ]; then
    echo "⚠️  Belə bir instans tapılmadı: $CATALINA_BASE"
    exit 1
fi

# 1. Söndürmə mərhələsi
echo "🔻 Tomcat instansı bağlanır: $instance_name"
$CATALINA_HOME/bin/shutdown.sh
if [ $? -eq 0 ]; then
    echo "✅ $instance_name instansı bağlandı."
else
    echo "⚠️ $instance_name instansını bağlamaq alınmadı və ya artıq bağlıdır."
fi

# 2. Kiçik fasilə (tam bağlanması üçün)
echo "⏳ 3 saniyə gözlənilir..."
sleep 3

# 3. Yenidən işə salma
echo "🚀 Tomcat instansı yenidən işə salınır: $instance_name"
$CATALINA_HOME/bin/startup.sh
if [ $? -eq 0 ]; then
    echo "✅ $instance_name instansı uğurla yenidən işə salındı."
else
    echo "❌ $instance_name instansını yenidən işə salmaq alınmadı!"
fi

