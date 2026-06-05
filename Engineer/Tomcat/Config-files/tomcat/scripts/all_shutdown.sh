#!/bin/bash
# Bütün Tomcat instanslarını söndürən script

TOMCAT_BASE=/tomcat
INSTANCE_BASE=$TOMCAT_BASE/multi-instances
CATALINA_HOME=$TOMCAT_BASE/tomcat_versions/apache-tomcat-11.0.14

export CATALINA_HOME

echo "🔻 Bütün Tomcat instansları bağlanır..."
echo

# multi-instance qovluğundakı hər bir instans üçün shutdown.sh çağırır
for instance in $INSTANCE_BASE/*; do
    if [ -d "$instance" ]; then
        export CATALINA_BASE=$instance
        echo "🧩 Bağlanır: $(basename $instance)"
        $CATALINA_HOME/bin/shutdown.sh
        sleep 2
    fi
done

echo
echo "✅ Bütün Tomcat instansları bağlandı."

