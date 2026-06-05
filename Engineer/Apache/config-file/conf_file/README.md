# ------------------------------ httpd conf ------------------------

<VirtualHost *:443>

        ServerName      edu.lan
        ServerAdmin     rasim@edu.lan
        DocumentRoot    /var/www/html

    # SSL aktivləşdirilir
	SSLEngine on

    # Server sertifikatı (server + intermediate)
        SSLCertificateFile      /etc/httpd/ssl/serv+intr.cert.pem
        SSLCertificateKeyFile   /etc/httpd/ssl/edu.lan.key.pem

    # Client sertifikatlarını yoxlayan CA-lar
        SSLCACertificateFile    /etc/httpd/ssl/intr+root.cert.pem

    # Geri çəkilmiş sertifikatlar (CRL)
        SSLCARevocationFile     /etc/httpd/ssl/crl/intermediate.crl
        SSLCARevocationCheck   leaf

    # Client sertifikatı məcburidir
        SSLVerifyClient require
        SSLVerifyDepth  2

    # Log faylları   
	CustomLog       logs/edu-lan-access.log common
        ErrorLog        logs/edu-lan-error.log


    # CRL faylının web çıxışı
    Alias /crl/ "/etc/httpd/ssl/crl/"
    <Directory "/etc/httpd/ssl/crl">
        Options None
        AllowOverride None
        Require all granted
    </Directory>

</VirtualHost>

# ------------------------------ SSLCARevocationCheck ------------------------

 SSLCARevocationCheck leaf → yalnız son (server/user) sertifikatını yoxlayır

 SSLCARevocationCheck chain → bütün sertifikat zəncirini (server/user + intermediate + root) yoxlayır

| Setting | Client/Server cert | Intermediate CA | Root CA          |
| ------- | ------------------ | --------------- | ---------------- |
| leaf    | ✅                  | ❌               | ❌                |
| chain   | ✅                  | ✅               | (əgər CRL varsa) |




# ------------------------------ SSLVerifyClient ------------------------

| SSLVerifyClient dəyəri | Təsviri                                | Qeyd / İstifadə nümunəsi                                                                                          |
| ---------------------- | -------------------------------------- | ----------------------------------------------------------------------------------------------------------------- |
| **require**            | Client sertifikatı mütləq tələb olunur ✅ | Serverə qoşulan hər client sertifikat təqdim etməli və etibarlı olmalıdır. mTLS tətbiqi üçün istifadə olunur.     |
| **none**               | Client sertifikatı tələb olunmur ❌     | Server normal HTTPS xidməti göstərir, client sertifikatı yoxlanmır. Daxili və ya sadə HTTPS üçün istifadə olunur. |





# ------------------------------ Openssl.conf ------------------------

[ v3_ca ]
subjectKeyIdentifier    = hash
authorityKeyIdentifier  = keyid:always,issuer
basicConstraints        = critical, CA:true
keyUsage                = critical, keyCertSign, cRLSign
crlDistributionPoints   = URI:http://edu.lan/crl/root.crl

[ v3_intermediate_ca ]
subjectKeyIdentifier    = hash
authorityKeyIdentifier  = keyid:always,issuer
basicConstraints        = critical, CA:true, pathlen:0
keyUsage                = critical, keyCertSign, cRLSign
crlDistributionPoints   = URI:http://edu.lan/crl/intermediate.crl

[ usr_cert ]
basicConstraints        = critical, CA:FALSE
subjectKeyIdentifier    = hash
authorityKeyIdentifier  = keyid,issuer
keyUsage                = critical, digitalSignature, keyEncipherment
extendedKeyUsage        = clientAuth, emailProtection
crlDistributionPoints   = URI:http://edu.lan/crl/intermediate.crl
subjectAltName          = @alt_names_user

[ alt_names_user ]
DNS.1 = edu.lan
DNS.2 = ingress.lan
DNS.3 = comptia.lan
IP.1  = 192.168.153.15
IP.2  = 192.168.153.16

[ server_cert ]
basicConstraints        = critical, CA:FALSE
subjectKeyIdentifier    = hash
authorityKeyIdentifier  = keyid,issuer
keyUsage                = critical, digitalSignature, keyEncipherment
extendedKeyUsage        = serverAuth
crlDistributionPoints   = URI:http://edu.lan/crl/intermediate.crl
subjectAltName          = @alt_names

[ alt_names ]
DNS.1 = edu.lan
DNS.2 = ingress.lan
DNS.3 = comptia.lan
IP.1  = 192.168.153.15
IP.2  = 192.168.153.16



# ------------------------------ Kursun confu ------------------------

[ v3_ca ]
subjectKeyIdentifier = hash
authorityKeyIdentifier = keyid:always,issuer
basicConstraints = critical, CA:true
keyUsage = critical, digitalSignature, cRLSign, keyCertSign

[ v3_intermediate_ca ]
subjectKeyIdentifier = hash
authorityKeyIdentifier = keyid:always,issuer
basicConstraints = critical, CA:true, pathlen:0
keyUsage = critical, digitalSignature, cRLSign, keyCertSign

[ usr_cert ]
basicConstraints = CA:FALSE
nsCertType = client, email
nsComment = "OpenSSL Generated Client Certificate"
subjectKeyIdentifier = hash
authorityKeyIdentifier = keyid,issuer
keyUsage = critical, nonRepudiation, digitalSignature, keyEncipherment
extendedKeyUsage = clientAuth, emailProtection

[ server_cert ]
basicConstraints = CA:FALSE
nsCertType = server
nsComment = "OpenSSL Generated Server Certificate"
subjectKeyIdentifier = hash
authorityKeyIdentifier = keyid,issuer:always
keyUsage = critical, digitalSignature, keyEncipherment
extendedKeyUsage = serverAuth

