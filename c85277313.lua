--ティスティナの胎動
-- 效果：
-- ①：以场上1只表侧表示怪兽为对象才能把这张卡发动。发动后变成持有以下效果的效果怪兽（水族·光·10星·攻/守0）在怪兽区域特殊召唤（也当作陷阱卡使用）。
-- ●对方回合作为对象的表侧表示怪兽从场上离开时这张卡破坏。对方回合这张卡从场上离开时作为对象的表侧表示怪兽破坏。
local s,id,o=GetID()
-- 初始化卡片效果：注册卡片发动与特殊召唤为陷阱怪兽的①效果，以及对方回合联动破坏的三个连续事件效果 e2、e3、e4
function s.initial_effect(c)
	-- ①：以场上1只表侧表示怪兽为对象才能把这张卡发动。发动后变成持有以下效果的效果怪兽（水族·光·10星·攻/守0）在怪兽区域特殊召唤（也当作陷阱卡使用）。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- ●对方回合作为对象的表侧表示怪兽从场上离开时这张卡破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_LEAVE_FIELD)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCondition(s.condition)
	e2:SetOperation(s.sdestroy)
	c:RegisterEffect(e2)
	-- 在自身即将离场前记录当前是否处于无效状态，供离场后 e4 判定是否破坏对象怪兽
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e3:SetCode(EVENT_LEAVE_FIELD_P)
	e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e3:SetOperation(s.check)
	c:RegisterEffect(e3)
	-- 对方回合这张卡从场上离开时作为对象的表侧表示怪兽破坏。
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e4:SetCode(EVENT_LEAVE_FIELD)
	e4:SetLabelObject(e3)
	e4:SetCondition(s.condition)
	e4:SetOperation(s.tdestroy)
	c:RegisterEffect(e4)
end
-- ①效果的 Target 回调：校验对象并检测场上是否存在表侧表示怪兽、自己怪兽区有空位且可将本卡作为陷阱怪兽特殊召唤。【提示（YGO341）】本函数未检查 e:IsCostChecked()；但本卡为永续陷阱而非通常陷阱，「事务回滚」无法复制本卡，常规对局不受影响，仅在被其他忽略代价的复制效果调用时可能存在兼容性差异
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsFaceup() end
	-- 发动检测时确认双方怪兽区域存在至少1只可作为对象的表侧表示怪兽
	if chk==0 then return Duel.IsExistingTarget(Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil)
		-- 发动检测时确认自己怪兽区域至少有1个空位
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 发动检测时确认自己能把这张卡作为水族·光·10星·攻/守0的陷阱效果怪兽特殊召唤
		and Duel.IsPlayerCanSpecialSummonMonster(tp,id,0x1a4,TYPES_EFFECT_TRAP_MONSTER,0,0,10,RACE_AQUA,ATTRIBUTE_LIGHT) end
	-- 向己方玩家发送选择提示「请选择表侧表示的卡」
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 从双方怪兽区域选择1只表侧表示怪兽作为效果对象
	Duel.SelectTarget(tp,Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
	-- 设置当前连锁的操作信息：将这张卡自身特殊召唤
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- ①效果的 Operation 回调：再次检查自己怪兽区空位以及是否满足陷阱怪兽特殊召唤条件，不满足则不处理
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 处理时检查自己怪兽区域是否仍有空位
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0
		-- 处理时检查自己是否仍能把这张卡作为陷阱效果怪兽特殊召唤
		or not Duel.IsPlayerCanSpecialSummonMonster(tp,id,0x1a4,TYPES_EFFECT_TRAP_MONSTER,0,0,10,RACE_AQUA,ATTRIBUTE_LIGHT) then return end
	local c=e:GetHandler()
	c:AddMonsterAttribute(TYPE_EFFECT+TYPE_TRAP)
	-- 将这张卡自身以表侧表示特殊召唤到自己怪兽区域（作为效果怪兽且仍当作陷阱卡）
	Duel.SpecialSummon(c,0,tp,tp,true,false,POS_FACEUP)
	-- 获取发动时指定的对象怪兽
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then c:SetCardTarget(tc) end
end
-- e2/e4 的发动条件：当前是否为对方回合
function s.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 判定当前回合玩家是否为对方（1-tp）
	return Duel.GetTurnPlayer()==1-tp
end
-- e2 的处理函数：若绑定的永续对象怪兽包含在本次离场卡片组中，则以效果破坏这张卡自身
function s.sdestroy(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetHandler():GetFirstCardTarget()
	-- 检查永续对象是否存在且包含于本次离场事件 eg 中，若是则效果破坏这张卡自身
	if tc and eg:IsContains(tc) then Duel.Destroy(e:GetHandler(),REASON_EFFECT) end
end
-- e3 的处理函数：在本卡离场前（EVENT_LEAVE_FIELD_P）检测是否处于无效状态，无效记为 1 否则记为 0
function s.check(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsDisabled() then e:SetLabel(1) else e:SetLabel(0) end
end
-- e4 的处理函数：若离场前未被无效且永续对象仍在怪兽区域，则以效果破坏该对象怪兽
function s.tdestroy(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetHandler():GetFirstCardTarget()
	if e:GetLabelObject():GetLabel()==0 and tc and tc:IsLocation(LOCATION_MZONE) then
		-- 以效果破坏原本作为永续对象的表侧表示怪兽
		Duel.Destroy(tc,REASON_EFFECT)
	end
end
