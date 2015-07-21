import images


class RHELSourceTest(images.ImagesTest):

    def test_rhel_source(self):
        images.build('rhel-source-')
