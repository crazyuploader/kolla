import images


class RHELBinaryTest(images.ImagesTest):

    def test_rhel_binary(self):
        images.build('rhel-binary-')
