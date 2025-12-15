require 'socket'

sock = TCPSocket.new("EDIW-GSMITH.rockstar.t2.corp",20606)
#sock.write("/delete\n")
#sock.write("/create\n")

sock.write("/init\n")

save_set = "/save_set, "
save_set = save_set + "0, 0, 1, 'gregtest', 0, 2, "
save_set = save_set + "1, 100.0, 110.0, 120.0, '  point_a', 0, -1, "
save_set = save_set + "1, 200.0, 210.0, 220.0, 'point_b', 0, -1\n"

#puts(save_set)

sock.write(save_set)

#sock.write("/load_set 0 0\n")
#msg, sender = sock.recvfrom(512)
#puts(msg)

#sock.write("/delete_set\n")