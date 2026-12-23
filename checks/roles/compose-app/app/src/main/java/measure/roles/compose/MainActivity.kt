package measure.roles.compose

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.selection.selectable
import androidx.compose.foundation.selection.selectableGroup
import androidx.compose.foundation.selection.toggleable
import androidx.compose.foundation.text.input.rememberTextFieldState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.Button
import androidx.compose.material3.Checkbox
import androidx.compose.material3.DropdownMenuItem
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.ExposedDropdownMenuAnchorType
import androidx.compose.material3.ExposedDropdownMenuBox
import androidx.compose.material3.IconToggleButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.RadioButton
import androidx.compose.material3.Slider
import androidx.compose.material3.Switch
import androidx.compose.material3.Tab
import androidx.compose.material3.PrimaryTabRow
import androidx.compose.material3.Text
import androidx.compose.material3.TextField
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.clearAndSetSemantics
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.role
import androidx.compose.ui.semantics.selected
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.LinkAnnotation
import androidx.compose.ui.text.buildAnnotatedString
import androidx.compose.ui.text.withLink
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp

// The same 16 items as the native, Flutter and React Native roles apps, built the usual Compose way,
// in a fixed order so a TalkBack walk (swipe right) records what is said for each role and state.
class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContent { MaterialTheme { Screen() } }
    }
}

@Composable
fun Row(label: String, modifier: Modifier, control: @Composable () -> Unit) =
    Row(modifier.fillMaxWidth().padding(vertical = 4.dp), verticalAlignment = Alignment.CenterVertically) {
        control(); Text(label, Modifier.padding(start = 8.dp))
    }

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun Screen() {
    Column(Modifier.verticalScroll(rememberScrollState()).padding(16.dp, 48.dp), Arrangement.spacedBy(8.dp)) {
        // 1. Heading
        Text("Roles check", fontSize = 24.sp, modifier = Modifier.semantics { heading() })
        // 2. Button
        Button(onClick = {}) { Text("Continue") }
        // 3. Checkbox row, unchecked
        var email by remember { mutableStateOf(false) }
        Row("Email updates", Modifier.toggleable(email, role = Role.Checkbox) { email = it }) { Checkbox(email, null) }
        // 4. Radio group, Medium selected
        Column(Modifier.selectableGroup()) {
            for (size in listOf("Small", "Medium", "Large")) {
                Row(size, Modifier.selectable(size == "Medium", role = Role.RadioButton) {}) { RadioButton(size == "Medium", null) }
            }
        }
        // 5. Switch row, on
        Row("Wi-Fi", Modifier.toggleable(true, role = Role.Switch) {}) { Switch(true, null) }
        // 6. Toggle button, off (Compose has no toggle-button role: a toggleable with the Button role)
        Text("Bold", Modifier.toggleable(false, role = Role.Button) {}.padding(vertical = 8.dp))
        // 7. Dropdown with a label
        var open by remember { mutableStateOf(false) }
        val colour = rememberTextFieldState("Red")
        ExposedDropdownMenuBox(open, { open = it }) {
            TextField(colour, Modifier.menuAnchor(ExposedDropdownMenuAnchorType.PrimaryNotEditable), readOnly = true, label = { Text("Colour") })
            ExposedDropdownMenu(open, { open = false }) {
                for (c in listOf("Red", "Green", "Blue")) DropdownMenuItem({ Text(c) }, { open = false })
            }
        }
        // 8. Link inside text
        Text(buildAnnotatedString {
            append("Read the ")
            withLink(LinkAnnotation.Url("https://example.com/privacy")) { append("privacy policy") }
            append(".")
        })
        // 9. Link on its own
        Text(buildAnnotatedString { withLink(LinkAnnotation.Url("https://example.com/terms")) { append("Terms of use") } })
        // 10. Button marked selected
        Button(onClick = {}, Modifier.semantics { selected = true }) { Text("Standard shipping") }
        // 11. Custom radio, selected
        Text("Express shipping", Modifier.clickable {}.semantics { role = Role.RadioButton; selected = true })
        // 12. Custom radio, not selected
        Text("Pickup", Modifier.clickable {}.semantics { role = Role.RadioButton; selected = false })
        // 13. Tabs, Home selected
        PrimaryTabRow(selectedTabIndex = 0) {
            Tab(true, {}, text = { Text("Home") })
            Tab(false, {}, text = { Text("Search") })
        }
        // 14. Slider with a name
        Slider(0.6f, {}, Modifier.semantics(mergeDescendants = true) { contentDescription = "Brightness" })
        // 15. Icon toggle, on
        IconToggleButton(true, {}, Modifier.semantics { contentDescription = "Show password" }) { Text("👁", Modifier.clearAndSetSemantics {}) }
        // 16. End marker
        Text("End of list")
    }
}
