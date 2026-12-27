--機皇神龍アステリスク
-- 效果：
-- 这张卡不能通常召唤。自己场上的「机皇」怪兽是3只以上的场合可以特殊召唤。
-- ①：这张卡特殊召唤成功时，以这张卡以外的自己场上的「机皇」怪兽任意数量为对象才能发动。那些自己的「机皇」怪兽送去墓地。这张卡的攻击力变成这个效果送去墓地的怪兽的原本攻击力合计数值。
-- ②：每次同调怪兽特殊召唤发动。给与把那些怪兽特殊召唤的玩家1000伤害。
function c38522377.initial_effect(c)
	c:EnableReviveLimit()
	-- 这张卡不能通常召唤。自己场上的「机皇」怪兽是3只以上的场合可以特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_SPSUMMON_PROC)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetRange(LOCATION_HAND)
	e1:SetCondition(c38522377.spcon)
	c:RegisterEffect(e1)
	-- ①：这张卡特殊召唤成功时，以这张卡以外的自己场上的「机皇」怪兽任意数量为对象才能发动。那些自己的「机皇」怪兽送去墓地。这张卡的攻击力变成这个效果送去墓地的怪兽的原本攻击力合计数值。（脚本缺陷[YGO304]：e2为取对象效果，但c38522377.atktg缺少if chkc then对象转移校验）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(38522377,0))  --"攻击变化"
	e2:SetCategory(CATEGORY_ATKCHANGE+CATEGORY_TOGRAVE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetTarget(c38522377.atktg)
	e2:SetOperation(c38522377.atkop)
	c:RegisterEffect(e2)
	-- ②：每次同调怪兽特殊召唤发动。给与把那些怪兽特殊召唤的玩家1000伤害。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(38522377,1))  --"LP伤害"
	e3:SetCategory(CATEGORY_DAMAGE)
	e3:SetType(EFFECT_TYPE_TRIGGER_F+EFFECT_TYPE_FIELD)
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCondition(c38522377.damcon)
	e3:SetTarget(c38522377.damtg)
	e3:SetOperation(c38522377.damop)
	c:RegisterEffect(e3)
end
-- 定义筛选函数c38522377.spfilter：检查卡c是否为表侧表示的「机皇」（0x13）怪兽
function c38522377.spfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x13)
end
-- 定义特殊召唤手续条件函数c38522377.spcon：检查自己怪兽区有空位且场上存在至少3只表侧表示的「机皇」怪兽
function c38522377.spcon(e,c)
	if c==nil then return true end
	-- 检查本卡控制者自己怪兽区可用空格数是否大于0
	return Duel.GetLocationCount(c:GetControler(),LOCATION_MZONE)>0
		-- 检查自己怪兽区是否存在至少3只满足c38522377.spfilter的表侧表示「机皇」怪兽
		and Duel.IsExistingMatchingCard(c38522377.spfilter,c:GetControler(),LOCATION_MZONE,0,3,nil)
end
-- [确认缺陷/YGO304] 定义①效果的Target函数c38522377.atktg：取自己场上1~7只除本卡外的「机皇」怪兽为对象并登记送去墓地操作信息。错误原因：效果e2设置了EFFECT_FLAG_CARD_TARGET且函数签名带chkc参数，但函数体缺少if chkc then校验分支。实战影响：在暗迁士等转移对象的效果调用target(e,...,0,chkc)校验新对象时，代码会直接落入if chk==0 then判断是否存在任意合法目标，导致转移对象合法性校验失效，可能将对象转到不合法的卡（含本卡自身、非机皇或里侧怪兽）。正确思路：在开头补充if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and chkc~=e:GetHandler() and c38522377.spfilter(chkc) end。
function c38522377.atktg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 在chk==0时检查自己怪兽区是否存在至少1只除本卡外可被取对象的表侧「机皇」怪兽
	if chk==0 then return Duel.IsExistingTarget(c38522377.spfilter,tp,LOCATION_MZONE,0,1,e:GetHandler()) end
	-- 向自己发送选择提示：请选择要送去墓地的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让玩家在自己怪兽区中选择1~7只除本卡外的表侧「机皇」怪兽作为发动对象
	local g=Duel.SelectTarget(tp,c38522377.spfilter,tp,LOCATION_MZONE,0,1,7,e:GetHandler())
	-- 登记当前连锁的送去墓地操作信息，对象为所选怪兽组g，数量为g的张数
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,g,g:GetCount(),0,0)
end
-- 定义处理时对象复核函数c38522377.atkfilter：检查对象卡c仍与效果e保持联系且为表侧表示
function c38522377.atkfilter(c,e)
	return c:IsRelateToEffect(e) and c:IsFaceup()
end
-- 定义①效果的Operation函数c38522377.atkop：筛选仍有效且表侧的对象怪兽并送去墓地，若本卡仍有效且表侧，则攻击力变为实际进入墓地的怪兽原本攻击力合计
function c38522377.atkop(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁对象卡片组中筛选出仍与效果e有关联且处于表侧表示的怪兽
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(c38522377.atkfilter,nil,e)
	-- 将符合条件的「机皇」怪兽以效果原因送去墓地
	Duel.SendtoGrave(g,REASON_EFFECT)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) or c:IsFacedown() then return end
	-- 获取上一步实际操作的卡片组，并过滤出当前确实位于墓地的怪兽
	local og=Duel.GetOperatedGroup():Filter(Card.IsLocation,nil,LOCATION_GRAVE)
	local atk=og:GetSum(Card.GetBaseAttack)
	-- 这张卡的攻击力变成这个效果送去墓地的怪兽的原本攻击力合计数值。（注册永久变更本卡攻击力至atk的单卡效果，离场或效果无效时重置）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_SET_ATTACK_FINAL)
	e1:SetValue(atk)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)
	c:RegisterEffect(e1)
end
-- 定义②效果的发动条件函数c38522377.damcon：检查事件卡组eg中是否存在至少1只同调怪兽
function c38522377.damcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(Card.IsType,1,nil,TYPE_SYNCHRO)
end
-- 定义②效果的Target函数c38522377.damtg：遍历eg中的同调怪兽，统计是由自己、对方还是双方特殊召唤，并据此登记CATEGORY_DAMAGE操作信息
function c38522377.damtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	local t1=false
	local t2=false
	local tc=eg:GetFirst()
	while tc do
		if tc:IsType(TYPE_SYNCHRO) then
			if tc:IsSummonPlayer(tp) then t1=true else t2=true end
		end
		tc=eg:GetNext()
	end
	-- 若仅自己特殊召唤了同调怪兽，则登记对玩家tp造成1000点效果伤害的操作信息
	if t1 and not t2 then Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,tp,1000)
	-- 若仅对方特殊召唤了同调怪兽，则登记对玩家1-tp造成1000点效果伤害的操作信息
	elseif not t1 and t2 then Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,1000)
	-- 若双方同时特殊召唤了同调怪兽，则登记对双方玩家（PLAYER_ALL）各造成1000点效果伤害的操作信息
	else Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,PLAYER_ALL,1000) end
end
-- 定义②效果的Operation函数c38522377.damop：从操作信息读取受伤害玩家dp，对对应玩家（或双方同时）造成1000点效果伤害
function c38522377.damop(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁的CATEGORY_DAMAGE操作信息中取出目标玩家dp等参数
	local ex,g,gc,dp,dv=Duel.GetOperationInfo(0,CATEGORY_DAMAGE)
	-- 若dp不是PLAYER_ALL，则直接给与玩家dp造成1000点效果伤害
	if dp~=PLAYER_ALL then Duel.Damage(dp,1000,REASON_EFFECT)
	else
		-- 若双方均特殊召唤了同调怪兽，先以is_step=true步进方式给与自己1000点效果伤害
		Duel.Damage(tp,1000,REASON_EFFECT,true)
		-- 再以is_step=true步进方式给与对方1000点效果伤害
		Duel.Damage(1-tp,1000,REASON_EFFECT,true)
		-- 调用Duel.RDComplete()完成伤害步进处理，触发双方同时受伤的相关时点
		Duel.RDComplete()
	end
end
