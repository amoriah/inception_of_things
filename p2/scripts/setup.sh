export VAGRANT_HOME="~/goinfre/vagrant-home"
vagrant up

IP="192.168.56.110"
PROFILE="$(mktemp -d /tmp/iot-test.XXXX)"

until curl -s -o /dev/null -H "Host: app1.com" "http://$IP"; do sleep 2; done

google-chrome --user-data-dir="$PROFILE" \
  --host-resolver-rules="MAP app1.com $IP, MAP app2.com $IP" \
  http://app1.com http://app2.com "http://$IP" &