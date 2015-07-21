import images


class FedoraBinaryTest(images.ImagesTest):

    def test_fedora_binary(self):
        images.build('fedora-binary-')
