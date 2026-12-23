using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.UI;

namespace UnityPUBG.Scripts.MainMenu
{
    [RequireComponent(typeof(InputField))]
    public class PlayerInputField : MonoBehaviour
    {
        static string playerNamePrefKey = "PlayerName";

        #region 유니티 메시지
        private void Start()
        {
            InputField inputField = GetComponent<InputField>();
            string defaultName = PlayerPrefs.GetString(playerNamePrefKey, "Player");
            defaultName = string.IsNullOrWhiteSpace(defaultName) ? "Player" : defaultName.Trim();
            inputField.text = defaultName;

            PhotonNetwork.playerName = defaultName;
        }
        #endregion

        public void SetPlayerName(string value)
        {
            InputField inputField = GetComponent<InputField>();
            value = string.IsNullOrWhiteSpace(value) ? "Player" : value.Trim();
            if (inputField.text != value)
                inputField.text = value;

            PhotonNetwork.playerName = value;
            PlayerPrefs.SetString(playerNamePrefKey, value);

            //Debug.Log("PlayerName : " + PlayerPrefs.GetString(playerNamePrefKey));
        }
    }
}
