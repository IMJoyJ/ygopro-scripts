--ウォークライ・オーピス
-- 效果：
-- 这个卡名的②的效果1回合只能使用1次。
-- ①：自己场上的怪兽不存在的场合或者只有战士族怪兽的场合，这张卡可以不用解放作召唤。
-- ②：自己的战士族·地属性怪兽进行战斗的伤害计算后才能发动。从卡组把「战吼斗士·奥菲斯」以外的1只战士族·地属性怪兽送去墓地。那之后，自己场上的全部「战吼」怪兽的攻击力直到对方回合结束时上升200。
function c46169154.initial_effect(c)
	-- ①：自己场上的怪兽不存在的场合或者只有战士族怪兽的场合，这张卡可以不用解放作召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(46169154,0))  --"不用解放作召唤"
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_SUMMON_PROC)
	e1:SetCondition(c46169154.ntcon)
	e1:SetValue(1)
	c:RegisterEffect(e1)
	-- ②：自己的战士族·地属性怪兽进行战斗的伤害计算后才能发动。从卡组把「战吼斗士·奥菲斯」以外的1只战士族·地属性怪兽送去墓地。那之后，自己场上的全部「战吼」怪兽的攻击力直到对方回合结束时上升200。（真实缺陷：e1:SetCategory 误写为 CATEGORY_ATKCHANGE+CATEGORY_TOHAND，漏掉了 CATEGORY_TOGRAVE 且多写了不存在的 CATEGORY_TOHAND）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(46169154,1))
	e1:SetCategory(CATEGORY_ATKCHANGE+CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCode(EVENT_BATTLED)
	e1:SetCountLimit(1,46169154)
	e1:SetTarget(c46169154.tgtg)
	e1:SetOperation(c46169154.tgop)
	c:RegisterEffect(e1)
end
-- 过滤条件：检查怪兽是否为里侧表示或非战士族怪兽，用于判断己方场上是否全为表侧战士族怪兽
function c46169154.cfilter(c)
	return c:IsFacedown() or not c:IsRace(RACE_WARRIOR)
end
-- 效果①的召唤条件函数：确认这张卡等级5以上、己方怪兽区有空位，且己方场上无怪兽或仅存在表侧表示的战士族怪兽时可不用解放进行召唤
function c46169154.ntcon(e,c,minc)
	if c==nil then return true end
	local tp=c:GetControler()
	-- 检查免解放召唤标志 minc==0、这张卡等级在5星以上，且己方怪兽区有可用空格
	return minc==0 and c:IsLevelAbove(5) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查己方场上怪兽数为 0，或者场上不存在里侧表示及非战士族的怪兽
		and (Duel.GetFieldGroupCount(tp,LOCATION_MZONE,0)==0 or not Duel.IsExistingMatchingCard(c46169154.cfilter,tp,LOCATION_MZONE,0,1,nil))
end
-- 墓地送去目标过滤条件：要求为地属性、战士族、可以送去墓地且不是「战吼斗士·奥菲斯」(46169154)的卡组怪兽
function c46169154.tgfilter(c)
	return c:IsAttribute(ATTRIBUTE_EARTH) and c:IsRace(RACE_WARRIOR) and c:IsAbleToGrave() and not c:IsCode(46169154)
end
-- 战斗怪兽检查函数：确认参与战斗的怪兽存在、属于己方控制，且为地属性战士族怪兽
function c46169154.check(c,tp)
	return c and c:IsControler(tp) and c:IsAttribute(ATTRIBUTE_EARTH) and c:IsRace(RACE_WARRIOR)
end
-- 效果②的目标函数：检查本次战斗有己方地属性战士族怪兽参与、卡组存在可送墓的目标、且己方场上有可加攻的「战吼」怪兽
function c46169154.tgtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 确认本次战斗的攻击怪兽或被攻击怪兽中至少有1只是己方的地属性战士族怪兽
	if chk==0 then return (c46169154.check(Duel.GetAttacker(),tp) or c46169154.check(Duel.GetAttackTarget(),tp))
		-- 确认己方卡组存在至少1只满足 tgfilter 条件的怪兽可送去墓地
		and Duel.IsExistingMatchingCard(c46169154.tgfilter,tp,LOCATION_DECK,0,1,nil)
		-- 确认己方场上存在至少1只可获得攻击力提升的「战吼」怪兽（未确定战斗破坏）
		and Duel.IsExistingMatchingCard(c46169154.atkfilter,tp,LOCATION_MZONE,0,1,nil) end
	-- 设置操作信息：预计从己方卡组把1只怪兽送去墓地（CATEGORY_TOGRAVE）
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_DECK)
end
-- 加攻目标过滤条件：要求为己方场上表侧表示、属于「战吼」(0x15f)字段且未被确定战斗破坏的怪兽
function c46169154.atkfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x15f) and not c:IsStatus(STATUS_BATTLE_DESTROYED)
end
-- 效果②的处理函数：从卡组选择1只满足条件的战士族·地属性怪兽送去墓地；那之后，使己方场上全部「战吼」怪兽攻击力直到对方回合结束时上升200
function c46169154.tgop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 向己方玩家发送选择要送去墓地的卡的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 从己方卡组选择1只除「战吼斗士·奥菲斯」以外的战士族·地属性怪兽
	local g=Duel.SelectMatchingCard(tp,c46169154.tgfilter,tp,LOCATION_DECK,0,1,1,nil)
	-- 【真实缺陷 / YGO402】Operation 调用 Duel.SendtoGrave 将卡组怪兽送去墓地（且第45行正确设置了 SetOperationInfo(0,CATEGORY_TOGRAVE,...)），但效果 e1 的 SetCategory（第17行）却误写成了 CATEGORY_ATKCHANGE+CATEGORY_TOHAND，不仅漏写了 CATEGORY_TOGRAVE，还错写了根本不存在的 CATEGORY_TOHAND，会导致依赖 e:GetCategory() 判断的效果分类检测出错。应改为：e1:SetCategory(CATEGORY_ATKCHANGE+CATEGORY_TOGRAVE)
	if #g>0 and Duel.SendtoGrave(g,REASON_EFFECT)>0 then
		-- 插入处理断点，使送去墓地与后续攻击力上升视为先后不同时处理（对应卡文「那之后」）
		Duel.BreakEffect()
		-- 获取己方场上全部表侧表示且未被战斗破坏的「战吼」怪兽组
		local sg=Duel.GetMatchingGroup(c46169154.atkfilter,tp,LOCATION_MZONE,0,nil)
		-- 遍历己方场上满足条件的每一只「战吼」怪兽
		for tc in aux.Next(sg) do
			-- 那之后，自己场上的全部「战吼」怪兽的攻击力直到对方回合结束时上升200。
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_UPDATE_ATTACK)
			e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END+RESET_OPPO_TURN)
			e1:SetValue(200)
			tc:RegisterEffect(e1)
		end
	end
end
