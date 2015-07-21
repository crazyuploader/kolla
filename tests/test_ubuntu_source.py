import images


class UbuntuSourceTest(images.ImagesTest):

    def test_ubuntu_source(self):
        images.build('ubuntu-source-')
