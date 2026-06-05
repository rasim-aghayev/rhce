1.	Install openssl 
yum install openssl mod_ssl –y
2.	Create required directory
mkdir /CA_SERVER
cd / CA_SERVER
mkdir conf certs crl newcerts private intermediate csr
       	vi
3.	Edit openssl.cnf
dir             = /CA_SERVER
certificate     = $dir/certs/ca.cert.pem
private_key =   $dir/private/ca.key.pem
[ v3_ca ]
subjectKeyIdentifier = hash
authorityKeyIdentifier = keyid:always,issuer
basicConstraints = critical, CA:true
keyUsage = critical, digitalSignature, cRLSign, keyCertSign
crlDistributionPoints   = URI:http://edu.lan/crl/root.crl

[ v3_intermediate_ca ]
subjectKeyIdentifier = hash
authorityKeyIdentifier = keyid:always,issuer
basicConstraints = critical, CA:true, pathlen:0
keyUsage = critical, digitalSignature, cRLSign, keyCertSign
crlDistributionPoints   = URI:http://edu.lan/crl/intermediate.crl

[ usr_cert ]
basicConstraints = CA:FALSE
nsCertType = client, email
nsComment = "OpenSSL Generated Client Certificate"
subjectKeyIdentifier = hash
authorityKeyIdentifier = keyid,issuer
keyUsage = critical, nonRepudiation, digitalSignature, keyEncipherment
extendedKeyUsage = clientAuth, emailProtection
crlDistributionPoints   = URI:http://edu.lan/crl/intermediate.crl



[ server_cert ]
basicConstraints = CA:FALSE
nsCertType = server
nsComment = "OpenSSL Generated Server Certificate"
subjectKeyIdentifier = hash
authorityKeyIdentifier = keyid,issuer:always
keyUsage = critical, digitalSignature, keyEncipherment
extendedKeyUsage = serverAuth
crlDistributionPoints   = URI:http://edu.lan/crl/intermediate.crl


chmod 700 private 
touch index.txt
 	echo 1000 > serial 
echo 1000 > crlnumber

Create Root Private Key
	openssl genrsa -aes256 -out private/ca.key.pem 4096
	chmod 400 private/ca.key.pem
 

Create the root certificate
openssl req -config openssl.cnf       -key private/ca.key.pem       -new -x509 -days 7300 -sha256 -extensions v3_ca       -out certs/ca.cert.pem
Verify
	openssl x509 -noout -text -in certs/ca.cert.pem
Create the intermediate cert
Create intermadiate private key
openssl genrsa -aes256    -out private/intermediate.key.pem 4096
Create Reguest for intermadiate certificate 
            openssl req -config  openssl.cnf -new -sha256  -key private/intermediate.key.pem   -out csr/intermediate.csr.pem
To create an intermediate certificate, use the root CA with the v3_intermediate_ca extension to sign the intermediate CSR. The intermediate certificate should be valid for a shorter period than the root certificate
openssl ca -config openssl.cnf -extensions v3_intermediate_ca  -days 3650 -notext -md sha256  -in csr/intermediate.csr.pem  -out certs/intermediate.cert.pem
Verify the intermediate certificate
    	openssl x509 -noout -text -in certs/intermediate.cert.pem
cd intermediate/ 
touch index.txt
 echo 1000 > serial
echo 1000 > crlnumber
ll
Create the certificate chain file 
When an application (eg, a web browser) tries to verify a certificate signed by the intermediate CA, it must also verify the intermediate certificate against the root certificate. To complete the chain of trust, create a CA certificate chain to present to the application.To create the CA certificate chain, concatenate the intermediate and root certificates together. We will use this file later to verify certificates signed by the intermediate CA.


Sign server and client certificates
1.	Create private key for server certificate 

  openssl genrsa -aes256 -out private/tomcat.server.key.pem 2048

2.	Create reguest for certificate 

openssl req -config openssl.cnf  -key private/tomcat.server.key.pem -new -sha256 -out csr/tomcat.server.csr.pem  

3.	Sing The scr whit intermadiate certificate
    openssl ca -config openssl.cnf -extensions server_cert  -days 375 -notext -md sha256 -in csr/tomcat.server.csr.pem   -out certs/tomcat.server.cert.pem

4.	Use the CA certificate chain file we created earlier (CA_CHAIN.cert.pem) to verify that the new certificate has a valid chain of trust.

openssl verify -CAfile CA_CHAIN.cert.pem intermediate/certs/ingress.az_server.cert.pem

 If you’re signing a CSR from a third-party, you don’t have access to their private key so you only need to give them back the chain file (CA_CHAIN.cert.pem) and the certificate (ingress.az_server.cert.pem).
5.	Create clinet certificate 
openssl genrsa -out private/murad.ingress.az.key.pem 2048 
openssl req -new -key private/murad@ingress.az.key.pem -out csr/murad@ingress.az.key.csr.pem
openssl ca -config openssl.cnf   -extensions usr_cert  -notext -md sha256 -in csr/murad@ingress.az.key.csr.pem -out certs/murad@ingress.az.cert.pem
Deploy the certificate
You can now either deploy your new certificate to a server, or distribute the certificate to a client. When deploying to a server application (eg, Apache), you need to make the following files available:
Bundle contain
1.	Certificate Chain file 
2.	Certificate Private key
3.	Certificate 
 


Create CRL
 
                        openssl ca -config openssl.cnf -gencrl -out crl/intermediate.crl.pem
openssl ca  -config openssl.cnf   -revoke certs/murad.ingress.az.cert.pem

Create PFX
openssl pkcs12 -export -out certs/tomcat.pfx  -inkey private/tomcat.server.key.pem -in certs/tomcat.server.cert.pem  -certfile certs/ca.cert.pem -certfile ../certs/ca.c

add ssl certificate to nginx
 ssl_certificate     path to cert;
 ssl_certificate_key path to p_key;
ssl_password_file    key;

Create JKS
 keytool -importkeystore -srckeystore ingress_combined_cert.pfx -srcstoretype PKCS12 -destkeystore mykeystore.jks

   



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
DNS.2 = *.edu.lan
DNS.3 = ingress.lan
DNS.4 = *.ingress.lan
DNS.5 = comptia.lan
DNS.6 = *.comptia.lan
IP.1  = 192.168.153.15
IP.2  = 192.168.153.16

