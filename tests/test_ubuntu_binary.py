import images


class UbuntuBinaryTest(images.ImagesTest):

    def test_ubuntu_binary(self):
        images.build('ubuntu-binary-')
