frontend firsthaproxy_az
    bind *:443 ssl crt /etc/haproxy/ssl/firsthaproxy.pem ca-file /etc/haproxy/ssl/client-ca.pem verify required
    acl url_static       path_beg       -i /static /images /javascript /stylesheets
    acl url_static       path_end       -i .jpg .gif .png .css .js

    acl url_test_firsthaproxy_az hdr_dom(host) -i firsthaproxy.az

    http-request redirect scheme https code 301 unless { ssl_fc }
    http-request auth unless { http_auth(myusers) }


    use_backend backend_firsthaproxy_az          if url_test_firsthaproxy_az
    default_backend             backend_firsthaproxy_az


frontend secondhaproxy_az
    bind *:8080
    bind *:444 ssl crt /etc/haproxy/ssl/secondhaproxy.pem ca-file /etc/haproxy/ssl/client-ca.pem verify required
    acl url_static       path_beg       -i /static /images /javascript /stylesheets /sample
    acl url_static       path_end       -i .jpg .gif .png .css .js

    acl url_test_secondhaproxy_az hdr_dom(host) -i secondhaproxy.az

    http-request redirect location https://secondhaproxy.az:444%[url] code 301 unless { ssl_fc }

    use_backend backend_secondhaproxy_az          if url_test_secondhaproxy_az
    default_backend             backend_secondhaproxy_az

#---------------------------------------------------------------------
# static backend for serving up images, stylesheets and such
#---------------------------------------------------------------------
backend backend_firsthaproxy_az
    balance     roundrobin
    server      tomcat1 192.168.153.11:8081 check
    server      tomcat2 192.168.153.11:8082 check

backend backend_secondhaproxy_az
    balance     roundrobin
    server      tomcat1 192.168.153.11:8083 check
    server      tomcat2 192.168.153.11:8084 check



#---------------------------------------------------------------------
#           SSL Parametrləri və İstifadə Məqsədləri
#---------------------------------------------------------------------

| Parametr            | Təsviri                                                              |
| ------------------- | -------------------------------------------------------------------- |
| **crt**             | Server sertifikatı + intermediate sertifikatı + server private key ✅ |
| **ca-file**         | Client sertifikatlarını yoxlamaq üçün intermediate + root CA chain ✅ |
| **verify required** | Client sertifikatı mütləq tələb olunur və CA ilə yoxlanılır ✅        |
| **crl-file**        | Ləğv olunmuş client sertifikatlarını bloklayır (intermedia generate + root generate --> (revoke.pem) chain yaradirsan) ✅                     |


#---------------------------------------------------------------------
#                   verify Parametrinin Növləri
#---------------------------------------------------------------------

| Növ                | Təsviri                                                              |
| ------------------ | -------------------------------------------------------------------- |
| **none**           | Client sertifikatı tələb olunmur və yoxlanmır.                       |
| **optional**       | Client sertifikatı təqdim edilə bilər, varsa yoxlanır.               |
| **optional_no_ca** | Client sertifikatı təqdim edilə bilər, amma CA yoxlaması aparılmır.  |
| **required**       | Client sertifikatı mütləq tələb olunur və CA chain ilə tam yoxlanır. |


log-format {\"haproxy_clientIP\":\"%ci\",\"haproxy_clientPort\":\"%cp\",\"haproxy_dateTime\":\"%t\",\"haproxy_frontendNameTransport\":\"%ft\",\"haproxy_backend\":\"%b\",\"haproxy_serverName\":\"%s\",\"haproxy_Tw\":\"%Tw\",\"haproxy_Tc\":\"%Tc\",\"haproxy_Tt\":\"%Tt\",\"haproxy_bytesRead\":\"%B\",\"haproxy_terminationState\":\"%ts\",\"haproxy_actconn\":%ac,\"haproxy_FrontendCurrentConn\":%fc,\"haproxy_backendCurrentConn\":%bc,\"haproxy_serverConcurrentConn\":%sc,\"haproxy_retries\":%rc,\"haproxy_srvQueue\":%sq,\"haproxy_backendQueue\":%bq,\"haproxy_backendSourceIP\":\"%bi\",\"haproxy_backendSourcePort\":\"%bp\",\"haproxy_statusCode\":\"%ST\",\"haproxy_serverIP\":\"%si\",\"haproxy_serverPort\":\"%sp\",\"haproxy_frontendIP\":\"%fi\",\"haproxy_frontendPort\":\"%fp\",\"haproxy_capturedRequestHeaders\":\"%hr\",\"haproxy_httpRequest\":\"%hr\",\"HTTP_request_URI\":,\"HTTP_request_URI_query_string\":,\"Server_Name\":\"%s\",\"Request_Headers\}


log-format {"Klientin_IP_unvani":"%ci","Klientin_portu":"%cp","Sorğunun_tarixi_ve_vaxti":"%t","Frontend_adi_ve_protokol":"%ft","Backend_adi":"%b","Backend_serverin_adi":"%s","Queue_gozleme_vaxti_ms":"%Tw","Servere_qosulma_vaxti_ms":"%Tc","Umumi_sorgu_vaxti_ms":"%Tt","Oxunan_byte_sayi":"%B","Sessiyanin_bitme_veziyyeti":"%ts","Aktiv_connection_sayi":%ac,"Frontend_uzre_cari_connection":%fc,"Backend_uzre_cari_connection":%bc,"Server_uzre_aktiv_connection":%sc,"Retry_sayi":%rc,"Server_queue_uzunlugu":%sq,"Backend_queue_uzunlugu":%bq,"Backend_source_IP":"%bi","Backend_source_port":"%bp","HTTP_status_kodu":"%ST","Backend_server_IP":"%si","Backend_server_port":"%sp","Frontend_IP":"%fi","Frontend_port":"%fp","Tutulmus_HTTP_headerler":"%hrl","Tam_HTTP_sorgusu":"%HM %HP %HV","Request_URI":"%HP","Request_URI_query_string":"%HQ","Server_adi":"%s","Request_headerler":"%hrl"}
