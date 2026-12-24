using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.SceneManagement;


namespace UnityPUBG.Scripts.MainMenu
{
    public class Launcher : Photon.PunBehaviour
    {
        public static Launcher Instance
        {
            private set
            {
                _instance = value;
            }
            get
            {
                return _instance;
            }
        }
        private static Launcher _instance;

        public PhotonLogLevel Loglevel = PhotonLogLevel.Full;
        [Tooltip("The maximum number of players per room, When a room is full, it can't be joined by new players, and so new room will be created")]
        public byte MaxPlayersPerRoom = 4;
        [Tooltip("The UI Panel to let the user enter name, connect and play")]
        public GameObject controlPanel;
        [Tooltip("The UI Label to inform the user that the connection is in progress")]
        public GameObject progressLabel;
        [Tooltip("How Many Players In Room")]
        public UnityEngine.UI.Text PlayerCount;

        private string _gameVersion = "1";
        private bool isConnecting;
        private UnityEngine.UI.Text progressText;

        #region MonoBehaviour CallBacks
        private void Awake()
        {
            //Screen.SetResolution(1980, 1080, true);

            PhotonNetwork.logLevel = Loglevel;

            PhotonNetwork.autoJoinLobby = false;

            PhotonNetwork.automaticallySyncScene = true;

            Instance = this;
        }

        private void Start()
        {
            if (progressLabel != null)
            {
                progressText = progressLabel.GetComponentInChildren<UnityEngine.UI.Text>();
                progressLabel.SetActive(false);
            }
            //controlPanel.SetActive(true);
        }
        #endregion

        /// <summary>
        /// 서버와 연결.
        /// 방에 들어간다.
        /// </summary>
        public void Connect()
        {
            if (isConnecting)
                return;

            isConnecting = true;
            SetProgressStatus("Connecting to match service...");
            if (progressLabel != null)
                progressLabel.SetActive(true);
            if (PlayerCount != null)
                PlayerCount.gameObject.SetActive(false);
            GameObject titleImage = GameObject.Find("TitleImage");
            if (titleImage != null)
                titleImage.SetActive(false);
            if (controlPanel != null)
                controlPanel.SetActive(false);

            if (PhotonNetwork.connected)
            {
                PhotonNetwork.JoinRandomRoom();
            }
            else
            {
                PhotonNetwork.ConnectUsingSettings(_gameVersion);
            }
        }

        #region Photon.PunBehaviour CallBacks
        public override void OnConnectedToMaster()
        {
            //base.OnConnectedToMaster(); 
            Debug.Log("Launcher : OnConnectedToMaster() was called by PUN");
            if (isConnecting)
            {
                SetProgressStatus("Finding a match...");
                PhotonNetwork.JoinRandomRoom();
            }
        }

        public override void OnDisconnectedFromPhoton()
        {
            isConnecting = false;
            if (progressLabel != null)
                progressLabel.SetActive(false);
            if (controlPanel != null)
                controlPanel.SetActive(true);
            if (PlayerCount != null)
            {
                PlayerCount.text = "Connection lost. Tap Connect to retry.";
                PlayerCount.gameObject.SetActive(true);
            }
            //base.OnDisconnectedFromPhoton();
            //PhotonNetwork.LeaveRoom();
            Debug.LogWarning("Laucher : OnDisconnectedFromPhoton() was called by PUN");
        }

        public override void OnPhotonRandomJoinFailed(object[] codeAndMsg)
        {
            //base.OnPhotonRandomJoinFailed(codeAndMsg);

            Debug.Log("Launcher : OnPhotonRandomJoinFailed() was called by PUN. No random room available, so we create one.\n Calling : PhotonNetwork.CreateRoom(null, new RoomOptions(){maxPlayers = MaxPlayerPerRoom}, null;");

            SetProgressStatus("No open match found. Creating a room...");
            PhotonNetwork.CreateRoom(null, new RoomOptions() { MaxPlayers = MaxPlayersPerRoom }, null);
        }

        public override void OnJoinedRoom()
        {
            isConnecting = false;
            PlayerCount.text = "Players : " + PhotonNetwork.playerList.Length + "/" + MaxPlayersPerRoom;
            PlayerCount.gameObject.SetActive(true);
            if (progressLabel != null && progressLabel.transform.parent != null)
                progressLabel.transform.parent.gameObject.SetActive(false);

            Debug.Log("Launcher : OnJoinedRoom() called by PUN, Now this client is in a room");

#if UNITY_EDITOR
            if (PhotonNetwork.playerList.Length == MaxPlayersPerRoom)
                Lobby.PTManager.Instance.StartGame();
            else
                Debug.Log("PlayerCount : " + PhotonNetwork.playerList.Length);
#endif
        }

        private void SetProgressStatus(string message)
        {
            if (progressText != null)
                progressText.text = message;
        }
        #endregion
    }
}
