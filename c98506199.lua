--ウィンドペガサス＠イグニスター
-- 效果：
-- 调整＋调整以外的怪兽1只以上
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：自己主要阶段才能发动。选最多有自己场上的「@火灵天星」怪兽数量的对方场上的魔法·陷阱卡破坏。
-- ②：这张卡在场上·墓地存在的状态，这张卡以外的自己场上的卡被战斗或者对方的效果破坏的场合，把这张卡除外，以对方场上1张卡为对象才能发动。那张卡回到持有者卡组。
function c98506199.initial_effect(c)
	c:EnableReviveLimit()
	-- 为卡片注册标准同调召唤手续：1只调整怪兽＋1只以上调整以外的怪兽。（关于第9行 LUA105「aux.NonTuner 参数不足」警告：经核查 DataEditorX/data/procedure.lua，Auxiliary.NonTuner(f,...) 在未传参时 f 默认为 nil，闭包内 not f 直接短路返回 true，运行时与 aux.NonTuner(nil) 完全等价、不存在任何功能缺陷，故该警告属误报；但按脚本编写规范显式写作 aux.NonTuner(nil) 可读性更好。）
	aux.AddSynchroProcedure(c,nil,aux.NonTuner(),1)
	-- 调整＋调整以外的怪兽1只以上 这个卡名的①②的效果1回合各能使用1次。 ①：自己主要阶段才能发动。把最多有自己场上的「@火灵天星」怪兽数量的对方场上的魔法·陷阱卡破坏。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(98506199,0))
	e1:SetCategory(CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,98506199)
	e1:SetTarget(c98506199.destg)
	e1:SetOperation(c98506199.desop)
	c:RegisterEffect(e1)
	-- ②：这张卡在怪兽区域或墓地存在的状态，这张卡以外的自己场上的卡被战斗或者对方的效果破坏的场合，把这张卡除外，以对方场上1张卡为对象才能发动。那张卡回到卡组。（注：使用独立卡名次数 ID 98506200 实现②效果每回合1次，与①效果 98506199 互不共用；带有 EFFECT_FLAG_DAMAGE_STEP 允许在伤害步骤发动，符合官方裁定。）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(98506199,1))  --"对方卡回到卡组"
	e2:SetCategory(CATEGORY_TODECK)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
	e2:SetCode(EVENT_DESTROYED)
	e2:SetRange(LOCATION_MZONE+LOCATION_GRAVE)
	e2:SetCountLimit(1,98506200)
	e2:SetCondition(c98506199.tdcon)
	-- 设置②效果的发动代价为 aux.bfgcost：检查这张卡能否作为代价除外，并将怪兽区域或墓地的这张卡表侧表示除外。
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(c98506199.tdtg)
	e2:SetOperation(c98506199.tdop)
	c:RegisterEffect(e2)
end
-- 计数过滤函数：判断卡片是否为表侧表示且卡名字段包含「@火灵天星」（0x135）的卡。
function c98506199.ctfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x135)
end
-- ①效果的目标函数：发动时校验自己怪兽区域至少有1只表侧表示的「@火灵天星」怪兽，且对方场上至少有1张魔法·陷阱卡，并登记破坏操作信息。
function c98506199.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件校验：确认自己主要怪兽区/额外怪兽区存在至少1只表侧表示的「@火灵天星」怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(c98506199.ctfilter,tp,LOCATION_MZONE,0,1,nil)
		-- 发动条件校验：确认对方场上（包含魔陷区及场地区）存在至少1张魔法或陷阱卡。
		and Duel.IsExistingMatchingCard(Card.IsType,tp,0,LOCATION_ONFIELD,1,nil,TYPE_SPELL+TYPE_TRAP) end
	-- 获取对方场上所有魔法·陷阱卡组成的卡片组 g，用于设置操作信息。
	local g=Duel.GetMatchingGroup(Card.IsType,tp,0,LOCATION_ONFIELD,nil,TYPE_SPELL+TYPE_TRAP)
	-- 设置当前连锁的破坏操作信息：预计破坏对方场上至少1张魔法·陷阱卡 g（不取对象，至少破坏1张）。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
end
-- ①效果的效果处理函数：在效果处理时重新统计自己场上表侧表示的「@火灵天星」怪兽数量 ct，再从对方场上的魔法·陷阱卡中选择 1~ct 张进行提示并破坏（与官方裁定「处理时确认数量」一致）。
function c98506199.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 在效果处理时统计自己怪兽区域表侧表示的「@火灵天星」怪兽数量 ct。
	local ct=Duel.GetMatchingGroupCount(c98506199.ctfilter,tp,LOCATION_MZONE,0,nil)
	-- 获取效果处理时对方场上所有魔法·陷阱卡组成的卡片组 g。
	local g=Duel.GetMatchingGroup(Card.IsType,tp,0,LOCATION_ONFIELD,nil,TYPE_SPELL+TYPE_TRAP)
	if ct>0 and g:GetCount()>0 then
		-- 向发动玩家 tp 发送选择提示信息「请选择要破坏的卡」。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
		local dg=g:Select(tp,1,ct,nil)
		-- 手动向双方展示被选中卡片组 dg 的选择提示动画（因本效果不取对象）。
		Duel.HintSelection(dg)
		-- 以效果破坏原因 REASON_EFFECT 破坏所选的对方魔法·陷阱卡组 dg。
		Duel.Destroy(dg,REASON_EFFECT)
	end
end
-- ②效果的诱发条件过滤函数：判断被破坏的卡 c 上一个控制者是否为自己（tp）、破坏前位置是否在场上，且破坏原因为战斗破坏（REASON_BATTLE）或由对方（1-tp）引起的效果破坏（REASON_EFFECT）。
function c98506199.cfilter(c,tp)
	return c:IsPreviousControler(tp) and c:IsPreviousLocation(LOCATION_ONFIELD)
		and (c:IsReason(REASON_BATTLE) or c:IsReason(REASON_EFFECT) and c:GetReasonPlayer()==1-tp)
end
-- ②效果的发动条件：确认本卡自身不在本次被破坏的卡片组 eg 中（与官方 FAQ fid=22856 一致：若自身与自己场上其他卡同时被对方效果破坏则不能发动），且 eg 中至少存在1张满足 cfilter 的自己场上被破坏的卡。
function c98506199.tdcon(e,tp,eg,ep,ev,re,r,rp)
	return not eg:IsContains(e:GetHandler()) and eg:IsExists(c98506199.cfilter,1,nil,tp)
end
-- ②效果的目标函数：检查并选择对方场上1张可返回卡组的卡作为对象，并登记返回卡组的操作信息（chkc 分支用于连锁确认对象有效性）。
function c98506199.tdtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsOnField() and chkc:IsControler(1-tp) and chkc:IsAbleToDeck() end
	-- 发动条件校验：确认对方场上存在至少1张可返回卡组的卡且能够成为效果对象。
	if chk==0 then return Duel.IsExistingTarget(Card.IsAbleToDeck,tp,0,LOCATION_ONFIELD,1,nil) end
	-- 向发动玩家 tp 发送选择提示信息「请选择要返回卡组的卡」。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 让发动玩家 tp 选择对方场上1张可返回卡组的卡设为本效果对象并存入卡片组 g。
	local g=Duel.SelectTarget(tp,Card.IsAbleToDeck,tp,0,LOCATION_ONFIELD,1,1,nil)
	-- 设置当前连锁的返回卡组操作信息：对象为 g，数量为 1。
	Duel.SetOperationInfo(0,CATEGORY_TODECK,g,1,0,0)
end
-- ②效果的效果处理函数：获取目标卡，若其仍与本效果保持联系，则将其以效果弹回持有者卡组并洗牌（额外卡组怪兽会自动回额外卡组）。
function c98506199.tdop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的唯一对象卡 tc。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 以效果原因 REASON_EFFECT 将目标卡 tc 送回持有者卡组并标记洗牌（SEQ_DECKSHUFFLE）。
		Duel.SendtoDeck(tc,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
	end
end
