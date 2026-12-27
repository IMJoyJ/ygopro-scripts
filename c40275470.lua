--人造人間－サイコ・エナジー・ショッカー
-- 效果：
-- 这个卡名的②的效果1回合只能使用1次。
-- ①：这张卡的卡名只要在场上·墓地存在当作「人造人-念力震慑者」使用。
-- ②：这张卡召唤·特殊召唤的场合才能发动。对方场上的陷阱卡全部破坏（里侧表示卡翻开确认）。那之后，这张卡的攻击力上升破坏数量×300。
-- ③：只要除这张卡外的有「时间黑魔术师」的卡名记述的怪兽在自己的场上或墓地存在，对方不能把陷阱卡的效果发动。
local s,id,o=GetID()
-- 卡片初始化函数，注册卡名变更①、记载卡名「时间黑魔术师」、召/特召触发效果②（e1/e2）以及永续封锁陷阱效果③（e3）
function s.initial_effect(c)
	-- 效果①：这张卡的卡名只要在场上·墓地存在当作「人造人-念力震慑者」（77585513）使用
	aux.EnableChangeCode(c,77585513,LOCATION_MZONE+LOCATION_GRAVE)
	-- 声明这张卡的效果文本记述了「时间黑魔术师」（40235813）的卡名
	aux.AddCodeList(c,40235813)
	-- 效果②：这个卡名的②的效果1回合只能使用1次。这张卡召唤·特殊召唤的场合才能发动。对方场上的陷阱卡全部破坏（里侧表示卡翻开确认）。那之后，这张卡的攻击力上升破坏数量×300。（含 e2 克隆对应特殊召唤成功时）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"破坏"
	e1:SetCategory(CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.destg)
	e1:SetOperation(s.desop)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e2)
	-- 效果③：只要除这张卡外的有「时间黑魔术师」的卡名记述的怪兽在自己的场上或墓地存在，对方不能把陷阱卡的效果发动（范围含场上里侧、表侧、墓地、除外等全部区域）
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetCode(EFFECT_CANNOT_TRIGGER)
	e3:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetTargetRange(0,0xff)
	e3:SetCondition(s.condition)
	e3:SetTarget(s.distg)
	c:RegisterEffect(e3)
end
-- 发动条件检查过滤函数，匹配对方场上的陷阱卡或魔法与陷阱区域（非场地格）的里侧表示卡
function s.desfilter(c)
	return c:IsType(TYPE_TRAP) or c:IsFacedown() and c:IsLocation(LOCATION_SZONE) and c:GetSequence()~=5
end
-- 操作信息用过滤函数，仅匹配对方场上表侧表示的陷阱卡（里侧卡属性未知不提前暴露）
function s.qdesfilter(c)
	return c:IsFaceup() and c:IsType(TYPE_TRAP)
end
-- 效果②的发动检查与操作信息设置函数，确认对方场上存在陷阱卡或非场地魔陷区里侧卡，并对已知表侧陷阱卡登记破坏信息
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查对方场上是否存在满足 s.desfilter 条件的卡片
	if chk==0 then return Duel.IsExistingMatchingCard(s.desfilter,tp,0,LOCATION_ONFIELD,1,nil) end
	-- 获取对方场上表侧表示的所有陷阱卡组
	local sg=Duel.GetMatchingGroup(s.qdesfilter,tp,0,LOCATION_ONFIELD,nil)
	if sg:GetCount()>0 then
		-- 若存在表侧陷阱卡，则设置操作信息：预计破坏这些已知陷阱卡
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,sg,sg:GetCount(),0,0)
	end
end
-- 过滤函数，匹配对方魔法与陷阱区域（排除场地区序号5）里的里侧表示卡
function s.cffilter(c)
	return c:IsFacedown() and c:IsLocation(LOCATION_SZONE) and c:GetSequence()~=5
end
-- 效果②的效果处理函数，先翻开确认对方魔陷区里侧卡，再破坏对方场上全部陷阱卡，若成功破坏则中断处理并上升自身攻击力（【真缺陷】第62行缺少 RESET_DISABLE，详见对应行注释）
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取对方魔法与陷阱区域（非场地区）所有里侧表示的卡
	local sg=Duel.GetMatchingGroup(s.cffilter,tp,0,LOCATION_ONFIELD,nil)
	-- 若存在里侧卡，则翻开给发动者 tp 确认
	if sg:GetCount()>0 then Duel.ConfirmCards(tp,sg) end
	-- 获取对方场上（含怪兽区中的陷阱怪兽及魔陷区）所有陷阱卡
	local dg=Duel.GetMatchingGroup(Card.IsType,tp,0,LOCATION_ONFIELD,nil,TYPE_TRAP)
	if dg:GetCount()>0 then
		-- 以效果为原因破坏这些陷阱卡，并记录实际破坏数量 atk
		local atk=Duel.Destroy(dg,REASON_EFFECT)
		if atk>0 and c:IsRelateToChain() and c:IsFaceup() then
			-- 插入 Duel.BreakEffect()，使破坏处理与攻击力上升处理视为不同时进行（符合官方补充信息）
			Duel.BreakEffect()
			-- 那之后，这张卡的攻击力上升破坏数量×300（为自身添加永久攻击力上升效果；【真缺陷】缺少 RESET_DISABLE，详见第62行注释）
			local e2=Effect.CreateEffect(c)
			e2:SetType(EFFECT_TYPE_SINGLE)
			e2:SetCode(EFFECT_UPDATE_ATTACK)
			-- 【真实缺陷/YGO401】此效果属于仅作用于自身的怪兽永久攻守增减效果，SetReset 缺少 RESET_DISABLE；按官方 OCG FAQ 18191 与 ocgcore field.cpp:2066、effect.cpp:76/88，当这张卡被无限泡影/效果遮蒙者等临时无效后，上升的攻击力本应永久解除且不再恢复；缺少 RESET_DISABLE 时临时无效仅会暂时压制该效果，回合结束无效解除后攻击力会错误回弹，应改为 RESET_EVENT+RESETS_STANDARD+RESET_DISABLE
			e2:SetReset(RESET_EVENT+RESETS_STANDARD)
			e2:SetValue(atk*300)
			c:RegisterEffect(e2)
		end
	end
end
-- 效果③的检查用过滤函数，匹配表侧表示或墓地中记述了「时间黑魔术师」卡名的怪兽卡
function s.cfilter(c)
	-- 判断卡片表侧存在或在墓地等公开状态（IsFaceupEx）、文本记载了「时间黑魔术师」（40235813）且属于怪兽卡
	return c:IsFaceupEx() and aux.IsCodeListed(c,40235813) and c:IsType(TYPE_MONSTER)
end
-- 效果③的适用条件函数，检查自己怪兽区或墓地是否存在除这张卡自身外的满足 s.cfilter 的怪兽
function s.condition(e)
	-- 检查控制者自己的怪兽区与墓地中是否至少存在1只除这张卡外的满足条件的怪兽
	return Duel.IsExistingMatchingCard(s.cfilter,e:GetHandlerPlayer(),LOCATION_MZONE+LOCATION_GRAVE,0,1,e:GetHandler())
end
-- 效果③的影响范围过滤函数，限制为所有陷阱卡（含卡片的发动与效果的发动）
function s.distg(e,c)
	return c:IsType(TYPE_TRAP)
end
