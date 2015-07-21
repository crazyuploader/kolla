import images


class CentosBinaryTest(images.ImagesTest):

    def test_centos_binary(self):
        self.build('centos-binary-')
