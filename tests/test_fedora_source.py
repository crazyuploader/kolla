import images


class FedoraSourceTest(images.ImagesTest):

    def test_fedora_source(self):
        images.build('fedora-source-')
