from virl2_client import ClientLibrary
client = ClientLibrary("https://192.168.122.5", "admin", "Cisco123", ssl_verify=False)

lab = client.create_lab("labor123")

r1 = lab.create_node("r1", "iol-xe", 50, 100)
r2 = lab.create_node("r2", "iol-xe", 50, 200)

r1_e01 = r1.create_interface(slot=1)
r2_e02 = r2.create_interface(slot=2)
lab.create_link(r1_e01, r2_e02)

lab.start()