--超重武者装留ファイヤー・アーマー
-- 效果：
-- ①：自己主要阶段以自己场上1只「超重武者」怪兽为对象才能发动。从自己的手卡·场上把这只怪兽当作装备卡使用给那只自己怪兽装备。装备怪兽的等级变成5星。
-- ②：把这张卡从手卡丢弃，以自己场上1只守备表示的「超重武者」怪兽为对象才能发动。直到回合结束时，那只怪兽的守备力下降800，不会被战斗·效果破坏。这个效果在对方回合也能发动。
function c4786063.initial_effect(c)
	-- ①：自己主要阶段以自己场上1只「超重武者」怪兽为对象才能发动。从自己的手卡·场上把这只怪兽当作装备卡使用给那只自己怪兽装备。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(4786063,0))  --"装备"
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetRange(LOCATION_HAND+LOCATION_MZONE)
	e1:SetTarget(c4786063.eqtg)
	e1:SetOperation(c4786063.eqop)
	c:RegisterEffect(e1)
	-- 装备怪兽的等级变成5星。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_EQUIP)
	e2:SetCode(EFFECT_CHANGE_LEVEL)
	e2:SetValue(5)
	c:RegisterEffect(e2)
	-- ②：把这张卡从手卡丢弃，以自己场上1只守备表示的「超重武者」怪兽为对象才能发动。直到回合结束时，那只怪兽的守备力下降800，不会被战斗·效果破坏。这个效果在对方回合也能发动。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(4786063,1))  --"破坏耐性"
	e3:SetCategory(CATEGORY_DEFCHANGE)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetHintTiming(TIMING_DAMAGE_STEP)
	e3:SetRange(LOCATION_HAND)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DAMAGE_STEP)
	-- 伤害步骤限制条件：使用 aux.dscon 确保该效果在伤害步骤中仅能于伤害计算前发动
	e3:SetCondition(aux.dscon)
	e3:SetCost(c4786063.cost)
	e3:SetTarget(c4786063.target)
	e3:SetOperation(c4786063.operation)
	c:RegisterEffect(e3)
end
-- 筛选函数：判定卡片是否为表侧表示的「超重武者」怪兽
function c4786063.eqfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x9a)
end
-- 效果①的对象处理函数：检查魔陷区空位及是否存在除自身外可装备的「超重武者」怪兽，并在确认后选择1只为对象（【静态诊断/真实缺陷 YGO304】：if chkc 分支漏排除了自身 e:GetHandler()）
function c4786063.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【静态诊断/真实缺陷 YGO304】：对象转移校验分支缺少自身排除条件 chkc~=e:GetHandler()，与下方 Duel.IsExistingTarget / Duel.SelectTarget 排除自身不一致；若对方连锁暗迁士等转移对象的效果，可能将装备对象非法转移到本卡自身，应补加 and chkc~=e:GetHandler()。
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c4786063.eqfilter(chkc) end
	-- 发动条件检测：检查自己魔陷区是否有至少1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 发动条件检测：检查自己怪兽区是否存在至少1只除这张卡自身外的「超重武者」表侧怪兽
		and Duel.IsExistingTarget(c4786063.eqfilter,tp,LOCATION_MZONE,0,1,e:GetHandler()) end
	-- 向发动方发送选择要装备目标的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让发动方从自己怪兽区选择1只除自身外的表侧「超重武者」怪兽作为装备对象
	Duel.SelectTarget(tp,c4786063.eqfilter,tp,LOCATION_MZONE,0,1,1,e:GetHandler())
end
-- 效果①的效果处理函数：校验自身及对象合法性后将自身装备给对象怪兽，并注册装备对象限制效果；若魔陷区满或对象失效则将自身送去墓地
function c4786063.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	if c:IsLocation(LOCATION_MZONE) and c:IsFacedown() then return end
	-- 获取当前连锁指定的装备对象怪兽
	local tc=Duel.GetFirstTarget()
	-- 检查魔陷区是否已无空位，或对象控制权改变、变成里侧、不再与效果有联系
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 or tc:IsControler(1-tp) or tc:IsFacedown() or not tc:IsRelateToEffect(e) then
		-- 若无法正常装备，则以效果原因将这张卡送去墓地
		Duel.SendtoGrave(c,REASON_EFFECT)
		return
	end
	-- 将这张卡作为装备卡装备给对象怪兽
	Duel.Equip(tp,c,tc)
	-- 设置装备对象限制（EFFECT_EQUIP_LIMIT）：仅限装备给「超重武者」怪兽
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_EQUIP_LIMIT)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD)
	e1:SetValue(c4786063.eqlimit)
	c:RegisterEffect(e1)
end
-- 装备限制判定函数：仅允许装备给卡名含有「超重武者」（0x9a）的怪兽
function c4786063.eqlimit(e,c)
	return c:IsSetCard(0x9a)
end
-- 效果②的发动代价函数：检查并将手卡中的这张卡作为代价丢弃送去墓地
function c4786063.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsDiscardable() end
	-- 以代价丢弃原因（REASON_COST+REASON_DISCARD）将这张卡从手卡送去墓地
	Duel.SendtoGrave(e:GetHandler(),REASON_COST+REASON_DISCARD)
end
-- 筛选函数：判定卡片是否为表侧守备表示的「超重武者」怪兽
function c4786063.filter(c)
	return c:IsPosition(POS_FACEUP_DEFENSE) and c:IsSetCard(0x9a)
end
-- 效果②的对象处理函数：检查并选择自己场上1只表侧守备表示的「超重武者」怪兽作为对象
function c4786063.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and c4786063.filter(chkc) end
	-- 发动条件检测：检查自己怪兽区是否存在至少1只表侧守备表示的「超重武者」怪兽
	if chk==0 then return Duel.IsExistingTarget(c4786063.filter,tp,LOCATION_MZONE,0,1,nil) end
	-- 向发动方发送选择表侧守备表示怪兽的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUPDEFENSE)  --"请选择表侧守备表示的怪兽"
	-- 让发动方从自己怪兽区选择1只表侧守备表示的「超重武者」怪兽作为对象
	Duel.SelectTarget(tp,c4786063.filter,tp,LOCATION_MZONE,0,1,1,nil)
end
-- 效果②的效果处理函数：若对象仍与效果有联系且为表侧表示，则施加守备力下降800以及不会被战斗·效果破坏的持续效果至回合结束
function c4786063.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的「超重武者」怪兽对象
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) and tc:IsFaceup() then
		-- 直到回合结束时，那只怪兽的守备力下降800
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_DEFENSE)
		e1:SetValue(-800)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
		-- 直到回合结束时，那只怪兽不会被战斗破坏（并通过克隆 e3 附加不会被效果破坏）
		local e2=Effect.CreateEffect(e:GetHandler())
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
		e2:SetRange(LOCATION_MZONE)
		e2:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
		e2:SetValue(1)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e2)
		local e3=e2:Clone()
		e3:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
		tc:RegisterEffect(e3)
	end
end
