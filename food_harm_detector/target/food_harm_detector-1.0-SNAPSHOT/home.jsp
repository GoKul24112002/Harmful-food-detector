<!DOCTYPE html>
<html>
<head>
    <title>Upload CSV or Excel</title>
</head>
<body>
    <h2>Upload CSV or Excel File</h2>
    <form action="UploadServlet" method="post" enctype="multipart/form-data">
        <input type="file" name="file" required />
        <br><br>
        <input type="submit" value="Upload File" />
    </form>
</body>
</html>
