require 'socket'

sock = TCPSocket.new("EDIW-GSMITH.rockstar.t2.corp",20607)

sock.write("/init\n")
sock.write("/make_sale, 0, 5")

sock.write("/load_set 0 0\n")
msg, sender = sock.recvfrom(512)
puts(msg)

#sock.write("/delete_set\n")