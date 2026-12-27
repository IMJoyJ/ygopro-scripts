--交響魔人マエストローク
-- 效果：
-- 4星怪兽×2
-- 1回合1次，把这张卡1个超量素材取除，选择对方场上表侧攻击表示存在的1只怪兽才能发动。选择的怪兽变成里侧守备表示。此外，只要这张卡在场上表侧表示存在，自己场上的名字带有「魔人」的超量怪兽被破坏的场合，可以作为代替把那怪兽1个超量素材取除。
function c25341652.initial_effect(c)
	-- 添加超量召唤手续：使用2只4星怪兽作为超量素材
	aux.AddXyzProcedure(c,nil,4,2)
	c:EnableReviveLimit()
	-- 1回合1次，把这张卡1个超量素材取除，选择对方场上表侧攻击表示存在的1只怪兽才能发动。选择的怪兽变成里侧守备表示。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(25341652,0))  --"变成里侧守备"
	e1:SetCategory(CATEGORY_POSITION+CATEGORY_MSET)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetCost(c25341652.poscost)
	e1:SetTarget(c25341652.postg)
	e1:SetOperation(c25341652.posop)
	c:RegisterEffect(e1)
	-- 此外，只要这张卡在场上表侧表示存在，自己场上的名字带有「魔人」的超量怪兽被破坏的场合，可以作为代替把那怪兽1个超量素材取除。【脚本缺陷/YGO312】repfilter与reptg缺少not c:IsReason(REASON_REPLACE)校验（且未限制战斗/效果破坏与TYPE_XYZ），可能引发非法的嵌套/链式破坏代替
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EFFECT_DESTROY_REPLACE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTarget(c25341652.reptg)
	e2:SetValue(c25341652.repval)
	e2:SetOperation(c25341652.repop)
	c:RegisterEffect(e2)
end
-- ①效果的发动代价函数：检查并从这张卡取除1个超量素材
function c25341652.poscost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end
-- 筛选函数：判定对方怪兽是否为表侧攻击表示且可以变为里侧守备表示
function c25341652.posfilter(c)
	return c:IsPosition(POS_FACEUP_ATTACK) and c:IsCanTurnSet()
end
-- ①效果的目标函数：检查并选择对方场上1只表侧攻击表示且可转里的怪兽作为对象，设置改变表示形式的操作信息
function c25341652.postg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(1-tp) and chkc:IsLocation(LOCATION_MZONE) and c25341652.posfilter(chkc) end
	-- 发动前检测对方怪兽区域是否存在至少1只满足posfilter条件且可被取对象的怪兽
	if chk==0 then return Duel.IsExistingTarget(c25341652.posfilter,tp,0,LOCATION_MZONE,1,nil) end
	-- 向发动玩家发送提示信息：请选择表侧攻击表示的怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUPATTACK)  --"请选择表侧攻击表示的怪兽"
	-- 让发动玩家选择对方怪兽区域1只满足posfilter条件的怪兽作为效果对象
	local g=Duel.SelectTarget(tp,c25341652.posfilter,tp,0,LOCATION_MZONE,1,1,nil)
	-- 设置当前连锁的操作信息为改变表示形式，对象为所选怪兽组g，数量为1
	Duel.SetOperationInfo(0,CATEGORY_POSITION,g,1,0,0)
end
-- ①效果的处理函数：若对象怪兽仍为表侧表示且与效果保持联系，将其变为里侧守备表示
function c25341652.posop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁的唯一对象卡
	local tc=Duel.GetFirstTarget()
	if tc:IsFaceup() and tc:IsRelateToEffect(e) then
		-- 将对象怪兽的表示形式变为里侧守备表示
		Duel.ChangePosition(tc,POS_FACEDOWN_DEFENSE)
	end
end
-- 破坏代替筛选函数：检查是否为己方怪兽区表侧表示的「魔人」怪兽且能取除1个超量素材。【脚本缺陷/YGO312】缺少not c:IsReason(REASON_REPLACE)校验（也未校验c:IsReason(REASON_BATTLE+REASON_EFFECT)和c:IsType(TYPE_XYZ)），可能对已经是破坏代替的破坏再次触发代替
function c25341652.repfilter(c,tp)
	return c:IsFaceup() and c:IsControler(tp) and c:IsLocation(LOCATION_MZONE) and c:IsSetCard(0x6d) and c:CheckRemoveOverlayCard(tp,1,REASON_EFFECT)
end
-- ②破坏代替效果的目标函数：检查即将被破坏的卡中是否存在可代替破坏的「魔人」怪兽，询问是否适用并在适用时记录对象。【脚本缺陷/YGO312】调用的repfilter缺少not c:IsReason(REASON_REPLACE)校验，存在将REASON_REPLACE破坏再次作为代替对象而引发非法嵌套/链式代替的风险；应在repfilter中补加and not c:IsReason(REASON_REPLACE)并限制破坏原因与TYPE_XYZ
function c25341652.reptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return eg:IsExists(c25341652.repfilter,1,nil,tp) end
	-- 询问发动玩家是否要对这张卡适用破坏代替效果（系统文本96）
	if Duel.SelectEffectYesNo(tp,e:GetHandler(),96) then
		local g=eg:Filter(c25341652.repfilter,nil,tp)
		-- 将筛选出需要代替破坏的卡片组g记录为当前效果的广义对象
		Duel.SetTargetCard(g)
		return true
	else return false end
end
-- ②破坏代替效果的适用判定函数：判断某张卡是否满足本卡的破坏代替条件
function c25341652.repval(e,c)
	return c25341652.repfilter(c,e:GetHandlerPlayer())
end
-- ②破坏代替效果的处理函数：遍历记录的对象卡片组，分别为每张卡取除1个超量素材作为破坏代替
function c25341652.repop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取在reptg中通过SetTargetCard记录的对象卡片组
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
	local tc=g:GetFirst()
	while tc do
		tc:RemoveOverlayCard(tp,1,1,REASON_EFFECT)
		tc=g:GetNext()
	end
end
