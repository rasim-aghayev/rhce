#!/bin/bash

ansible all -m yum_repository -a "name='EPEL_REPO' description='RHEL9 TEST REPO' baseurl='https://dl.fedoraproject.org/pub/epel/epel-release-latest-9.noarch.rmp' gpgkey='http://repo.mysql.com/RPM-GPG-KEY-mysql' gpgcheck=no enabled=no"
