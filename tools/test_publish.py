from publish import deploy
from unittest.mock import Mock
import unittest
class Test(unittest.TestCase):
 def test_ok(self):
    m=Mock(side_effect=[{'path':'operations/1'},{},{'done':True,'response':{'path':'assets/123','revisionId':'5','isPublished':True}}])
    self.assertEqual(deploy(b'<roblox/>','123',m,lambda _:None),'5')
    self.assertIn(b'"published": true',m.call_args_list[0].args[1])
 def test_fail(self):
    for item in [{'error':'failed'},{'done':True,'response':{}}]:
        with self.assertRaises(RuntimeError): deploy(b'x','123',Mock(side_effect=[{'path':'operations/1'},item]),lambda _:None)
    with self.assertRaises(ValueError): deploy(b'x','../')
if __name__=='__main__':unittest.main()
