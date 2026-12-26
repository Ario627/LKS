using System;
using System.ComponentModel;
using System.Data;
using System.Windows.Forms;
using SMECONERestaurant.Core;

namespace SMECONERestaurant.Forms.Base
{
    [DesignerCategory("Code")]
    public class BaseModuleForm : Form
    {
        private string[] _roles = new string[0];

        public BaseModuleForm() {}
        
        protected void ConfigureAccess(params string[] roles) => _roles = roles;

        protected override void OnLoad(EventArgs e)
        {
            if (LicenseManager.UsageMode == LicenseUsageMode.Designtime)
            {
                base.OnLoad(e);
                return;
            }

            if (_roles.Length > 0 && !Session.HasRole(_roles[0]))
            {
                MessageBox.Show("Akses ditolak", "Akses ditolaj", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                BeginInvoke(new Action(Close));
                return;
            }
            
            base.OnLoad(e);
            
        }
        
        protected virtual void LoadData() {}

        protected void RunSafe(Action action, string okMsg = null)
        {
            try
            {
                action();
                if (!string.IsNullOrWhiteSpace(okMsg))
                {
                    MessageBox.Show(okMsg, "Information", MessageBoxButtons.OK, MessageBoxIcon.Information);

                }
            }
            catch (Exception ex)
            {
                MessageBox.Show(ex.Message, "Error", MessageBoxButtons.OK, MessageBoxIcon.Error);
                
            }
        }

        protected void BindGrid(DataGridView g, DataTable dt)
        {
            g.DataSource = null;
            g.DataSource = dt;
            g.AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.Fill;
        }

        protected DataRow SelectedRow(DataGridView g) => (g.CurrentRow?.DataBoundItem as DataRowView)?.Row;
    }
    
}