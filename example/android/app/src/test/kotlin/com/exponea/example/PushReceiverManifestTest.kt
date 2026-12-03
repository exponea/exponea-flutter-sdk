package com.exponea.example

import java.io.File
import javax.xml.parsers.DocumentBuilderFactory
import org.junit.Assert.assertEquals
import org.junit.Test
import org.w3c.dom.Element

class PushReceiverManifestTest {
    companion object {
        private const val ANDROID_NS = "http://schemas.android.com/apk/res/android"
        private const val PLUGIN_MANIFEST = "../../../android/src/main/AndroidManifest.xml"
    }

    private fun findReceiver(name: String): Element {
        val factory = DocumentBuilderFactory.newInstance().apply { isNamespaceAware = true }
        val document = factory.newDocumentBuilder().parse(File(PLUGIN_MANIFEST))
        val receivers = document.getElementsByTagName("receiver")
        for (i in 0 until receivers.length) {
            val receiver = receivers.item(i) as Element
            if (receiver.getAttributeNS(ANDROID_NS, "name") == name) {
                return receiver
            }
        }
        throw AssertionError("Receiver $name is not declared in $PLUGIN_MANIFEST")
    }

    @Test
    fun `push receiver is not exported`() {
        val receiver = findReceiver(".ExponeaPushReceiver")
        assertEquals("false", receiver.getAttributeNS(ANDROID_NS, "exported"))
    }

    @Test
    fun `push receiver keeps push click actions`() {
        val receiver = findReceiver(".ExponeaPushReceiver")
        val actions = receiver.getElementsByTagName("action")
        val actionNames = (0 until actions.length).map {
            (actions.item(it) as Element).getAttributeNS(ANDROID_NS, "name")
        }.toSet()
        assertEquals(
            setOf(
                "com.exponea.sdk.action.PUSH_CLICKED",
                "com.exponea.sdk.action.PUSH_DEEPLINK_CLICKED",
                "com.exponea.sdk.action.PUSH_URL_CLICKED"
            ),
            actionNames
        )
    }
}
