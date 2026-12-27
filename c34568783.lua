--レアル・ジェネクス・ウンディーネ
-- 效果：
-- ①：1回合1次，从自己墓地把1只「次世代」怪兽除外才能发动。这张卡的属性也当作和那只怪兽相同属性使用。把调整除外发动的场合，可以再把这张卡直到回合结束时当作调整使用。
-- ②：自己场上有「次世代」同调怪兽存在的场合，以包含这张卡的自己墓地2只「次世代」怪兽为对象才能发动。那些怪兽加入手卡。这个回合，被送去自己墓地的卡不去墓地而除外。
local s,id,o=GetID()
-- 初始化卡片效果：注册①起动变属性/变调整效果（e1）与②墓地起动回收并施加除外重定向效果（e2）
function s.initial_effect(c)
	-- 对应效果原文：「①：1回合1次，从自己墓地把1只「次世代」怪兽除外才能发动。这张卡的属性也当作和那只怪兽相同属性使用。把调整除外发动的场合，可以再把这张卡直到回合结束时当作调整使用。」
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"变更属性"
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetCountLimit(1)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCost(s.cgcost)
	e1:SetOperation(s.cgop)
	c:RegisterEffect(e1)
	-- 对应效果原文：「②：自己场上有「次世代」同调怪兽存在的场合，以包含这张卡的自己墓地2只「次世代」怪兽为对象才能发动。那些怪兽加入手卡。这个回合，被送去自己墓地的卡不去墓地而除外。」
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"墓地回收"
	e2:SetCategory(CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCondition(s.thcon)
	e2:SetTarget(s.thtg)
	e2:SetOperation(s.thop)
	c:RegisterEffect(e2)
end
-- ①效果代价筛选函数：自己墓地的「次世代」（0x2）怪兽，要求属性与本卡当前不完全重合且可除外（注意第27行使用了错误的IsAbleToRemove谓词）
function s.cgfilter(c,mc)
	-- 【真缺陷/YGO352】`s.cgfilter` 仅用于代价函数 `s.cgcost` 配合 `Duel.Remove(...,REASON_COST)`，却使用了检查 `REASON_EFFECT` 的 `IsAbleToRemove()`，应改为 `IsAbleToRemoveAsCost()`；否则在仅禁止代价除外或仅禁止效果除外的场景下判定会失真。
	return c:IsType(TYPE_MONSTER) and c:IsSetCard(0x2) and c:IsAbleToRemove() and not c:IsAttribute(mc:GetAttribute())
end
-- ①效果的发动代价：从自己墓地选1只属性不同的「次世代」怪兽除外，并用SetLabel记录其属性与是否为调整
function s.cgcost(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 检查自己墓地是否存在至少1只满足cgfilter的怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(s.cgfilter,tp,LOCATION_GRAVE,0,1,nil,e:GetHandler()) end
	-- 发送选卡提示：「请选择要除外的卡」
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 从自己墓地选择1只满足cgfilter的「次世代」怪兽
	local g=Duel.SelectMatchingCard(tp,s.cgfilter,tp,LOCATION_GRAVE,0,1,1,nil,e:GetHandler())
	-- 将所选怪兽表侧表示以代价原因（REASON_COST）除外
	Duel.Remove(g,POS_FACEUP,REASON_COST)
	local rc=g:GetFirst()
	local tuner=rc:IsType(TYPE_TUNER) and 1 or 0
	e:SetLabel(rc:GetAttribute(),tuner)
end
-- ①效果的处理函数：给本卡追加所除外怪兽的属性；若除外的怪兽是调整且本卡不是调整，询问玩家是否中断处理后直到回合结束时也当作调整使用
function s.cgop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not (c:IsFaceup() and c:IsRelateToEffect(e)) then return end
	local att,tuner=e:GetLabel()
	if c:IsAttribute(att) then return end
	-- 对应效果原文：「这张卡的属性也当作和那只怪兽相同属性使用。」
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_ADD_ATTRIBUTE)
	e1:SetValue(att)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)
	c:RegisterEffect(e1)
	if tuner==1 and not c:IsType(TYPE_TUNER)
		-- 询问玩家是否把这张卡直到回合结束时当作调整使用
		and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then  --"是否把这张卡当作调整使用？"
		-- 中断当前效果处理，使追加属性与当作调整视为不同时处理
		Duel.BreakEffect()
		-- 对应效果原文：「把调整除外发动的场合，可以再把这张卡直到回合结束时当作调整使用。」
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e2:SetCode(EFFECT_ADD_TYPE)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		e2:SetValue(TYPE_TUNER)
		c:RegisterEffect(e2)
	end
end
-- ②效果条件筛选函数：表侧表示的「次世代」（0x2）同调怪兽
function s.cfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x2) and c:IsType(TYPE_SYNCHRO)
end
-- ②效果的发动条件：自己怪兽区存在至少1只表侧表示的「次世代」同调怪兽
function s.thcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己怪兽区是否存在满足cfilter的怪兽
	return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_MZONE,0,1,nil)
end
-- ②效果目标筛选函数：「次世代」（0x2）怪兽且可加入手卡
function s.tgfilter(c)
	return c:IsType(TYPE_MONSTER) and c:IsSetCard(0x2) and c:IsAbleToHand()
end
-- ②效果的目标函数：校验转移对象并确认墓地存在除本卡外至少1只其他「次世代」怪兽，且本卡自身也可加入手卡并成为对象
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and s.tgfilter(chkc) and chkc~=c end
	-- 检查自己墓地是否存在除本卡自身外至少1只符合tgfilter且可成为对象的卡
	if chk==0 then return Duel.IsExistingTarget(s.tgfilter,tp,LOCATION_GRAVE,0,1,c)
		and c:IsAbleToHand() and c:IsCanBeEffectTarget(e) end
	-- 发送选卡提示：「请选择要返回手牌的卡」
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)  --"请选择要返回手牌的卡"
	-- 从自己墓地选择除本卡外1只满足tgfilter的「次世代」怪兽作为对象
	local g=Duel.SelectTarget(tp,s.tgfilter,tp,LOCATION_GRAVE,0,1,1,c)
	-- 同时将本卡自身也设为当前连锁的对象
	Duel.SetTargetCard(c)
	g:AddCard(c)
	-- 设置连锁操作信息：将g中的2张卡（包含本卡）加入手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,2,0,0)
end
-- ②效果的处理函数：将仍与效果关联的对象怪兽加入手卡，然后施加直到回合结束时被送去自己墓地的卡改为除外的场效果
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁中指定的全部对象卡组
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
	local sg=g:Filter(Card.IsRelateToEffect,nil,e)
	if sg:GetCount()>0 then
		-- 将仍与效果关联的对象怪兽sg以效果原因加入持有者手卡
		Duel.SendtoHand(sg,nil,REASON_EFFECT)
	end
	-- 对应效果原文：「这个回合，被送去自己墓地的卡不去墓地而除外。」
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_SET_AVAILABLE+EFFECT_FLAG_IGNORE_RANGE+EFFECT_FLAG_IGNORE_IMMUNE)
	e1:SetCode(EFFECT_TO_GRAVE_REDIRECT)
	-- 【旧惯用法/YGO394表述有误】据 ocgcore (`field.cpp:3140`)，`EFFECT_TO_GRAVE_REDIRECT` 携带 `EFFECT_FLAG_IGNORE_RANGE` 时，`SetTargetRange` 仅用于通过 `& LOCATION_DECK`（`0x01`）判定是否禁止从卡组送墓作为代价；此处 `0xff` 含 `0x01`（正确阻止自己卡组堆墓代价，与 `c:GetOwner()==tp` 一致），而 `0xfe` 不含 `0x01`（并未阻止对方），因此实际上不会“误封双方”，与 `LOCATION_DECK,0` 等效，但按现代规范建议改写为 `LOCATION_DECK,0` 以免引起误解。
	e1:SetTargetRange(0xff,0xfe)
	e1:SetTarget(s.rmtg)
	e1:SetValue(LOCATION_REMOVED)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 将除外重定向效果e1注册为tp的全局场效果
	Duel.RegisterEffect(e1,tp)
end
-- 重定向过滤函数：仅对原本持有者（Owner）为tp的卡生效（即被送去自己墓地的卡）
function s.rmtg(e,c)
	local tp=e:GetHandlerPlayer()
	return c:GetOwner()==tp
end
