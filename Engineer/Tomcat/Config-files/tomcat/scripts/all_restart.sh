#!/bin/bash

# Bütün Tomcat instanslarını yenidən başladan script
TOMCAT_BASE=/tomcat
INSTANCE_BASE=$TOMCAT_BASE/multi-instances
CATALINA_HOME=$TOMCAT_BASE/tomcat_versions/apache-tomcat-11.0.14

export CATALINA_HOME

echo "🔁 Bütün Tomcat instansları yenidən başladılır..."
echo

# Bütün instansları tap və dövrə al
for instance in $INSTANCE_BASE/*; do
    if [ -d "$instance" ]; then
        export CATALINA_BASE=$instance
        instance_name=$(basename $instance)

        echo "🔻 Bağlanır: $instance_name"
        $CATALINA_HOME/bin/shutdown.sh
        sleep 3  # tam bağlanması üçün fasilə

        echo "🚀 İşə salınır: $instance_name"
        $CATALINA_HOME/bin/startup.sh
        echo "✅ $instance_name instansı yenidən başladı."
        echo "------------------------------------------"
        sleep 2
    fi
done

echo
echo "🎯 Bütün Tomcat instansları uğurla yenidən başladıldı."

