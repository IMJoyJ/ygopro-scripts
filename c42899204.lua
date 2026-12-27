--死配の呪眼
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：对方把怪兽攻击表示特殊召唤时，持有比那只怪兽高的攻击力的「咒眼」怪兽在自己场上存在的场合以那1只对方怪兽为对象才能把这张卡发动。得到那只怪兽的控制权。那只怪兽只要自己的魔法与陷阱区域有「太阴之咒眼」存在，也当作「咒眼」怪兽使用。那只怪兽从场上离开时这张卡破坏。
-- 【真实脚本缺陷·YGO257/YGO263】卡文明文规定「这个卡名的卡在1回合只能发动1张」，但 initial_effect 中完全缺失 SetCountLimit 与 FlagEffect 计数限制；实际影响是同一回合内可以反复发动多张「死配之咒眼」；正确思路是在 e1 注册前补上 e1:SetCountLimit(1,42899204+EFFECT_COUNT_CODE_OATH)
function c42899204.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张。①：对方把怪兽攻击表示特殊召唤时，持有比那只怪兽高的攻击力的「咒眼」怪兽在自己场上存在的场合以那1只对方怪兽为对象才能把这张卡发动。得到那只怪兽的控制权。（注意：脚本遗漏了1回合只能发动1张的次数限制）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_CONTROL)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_CANNOT_DISABLE)
	e1:SetTarget(c42899204.target)
	e1:SetOperation(c42899204.activate)
	-- 【真实脚本缺陷·YGO263】注册卡片发动效果 e1 前未调用 e1:SetCountLimit(1,42899204+EFFECT_COUNT_CODE_OATH)，导致「这个卡名的卡在1回合只能发动1张」的誓约限制完全未生效，同一回合可发动第2张；应补齐该 SetCountLimit 限制
	c:RegisterEffect(e1)
	-- 得到那只怪兽的控制权。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_TARGET)
	e2:SetCode(EFFECT_SET_CONTROL)
	e2:SetRange(LOCATION_SZONE)
	e2:SetValue(c42899204.ctval)
	c:RegisterEffect(e2)
	-- 那只怪兽只要自己的魔法与陷阱区域有「太阴之咒眼」存在，也当作「咒眼」怪兽使用。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_TARGET)
	e3:SetCode(EFFECT_ADD_SETCODE)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCondition(c42899204.setcon)
	e3:SetValue(0x129)
	c:RegisterEffect(e3)
	-- 那只怪兽从场上离开时这张卡破坏。
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_CONTINUOUS+EFFECT_TYPE_FIELD)
	e4:SetRange(LOCATION_SZONE)
	e4:SetCode(EVENT_LEAVE_FIELD)
	e4:SetCondition(c42899204.descon)
	e4:SetOperation(c42899204.desop)
	c:RegisterEffect(e4)
end
-- 筛选自己场上表侧表示的「咒眼」怪兽且攻击力严格高于目标怪兽攻击力 atk 的怪兽
function c42899204.filter(c,atk)
	return c:IsSetCard(0x129) and c:IsFaceup() and c:GetAttack()>atk
end
-- 筛选可作为效果对象的对方攻击表示怪兽，且自己场上存在攻击力比它高的「咒眼」怪兽
function c42899204.filter1(c,e,tp)
	return c:IsCanBeEffectTarget(e) and c:IsAttackPos() and c:IsControler(1-tp)
		-- 检查自己怪兽区域是否存在至少1只攻击力高于该对方怪兽的表侧表示「咒眼」怪兽
		and Duel.IsExistingMatchingCard(c42899204.filter,tp,LOCATION_MZONE,0,1,nil,c:GetAttack())
end
-- 发动时对象合法性检查与选择：验证刚特殊召唤的对方攻击表示怪兽，提示玩家选择1只取对象并登记控制权转移操作信息
function c42899204.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return eg:IsContains(chkc) and c42899204.filter1(chkc,e,tp) end
	if chk==0 then return eg:IsExists(c42899204.filter1,1,nil,e,tp) end
	-- 向发动方提示选择要改变控制权的怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONTROL)  --"请选择要改变控制权的怪兽"
	local tc=eg:FilterSelect(tp,c42899204.filter1,1,1,nil,e,tp):GetFirst()
	-- 将选中的对方怪兽设置为当前连锁的对象
	Duel.SetTargetCard(tc)
	-- 登记转移控制权的操作信息（影响对象为所选的1只怪兽）
	Duel.SetOperationInfo(0,CATEGORY_CONTROL,tc,1,0,0)
end
-- 效果处理：若这张卡与对象怪兽都仍与本效果相关联，则建立永续对象关系，使 e2/e3/e4 对该怪兽生效
function c42899204.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的对象怪兽
	local tc=Duel.GetFirstTarget()
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) and tc:IsRelateToEffect(e) then
		c:SetCardTarget(tc)
	end
end
-- 决定控制权归属：返回本卡（永续陷阱）的控制者玩家
function c42899204.ctval(e,c)
	return e:GetHandlerPlayer()
end
-- 筛选自己魔法与陷阱区域中表侧表示的「太阴之咒眼」（44133040）
function c42899204.filter2(c)
	return c:IsCode(44133040) and c:IsFaceup()
end
-- 判断 e3（追加「咒眼」字段）的适用条件：自己魔法与陷阱区域存在表侧表示的「太阴之咒眼」
function c42899204.setcon(e)
	-- 检查自己魔法与陷阱区域是否存在至少1张表侧表示的「太阴之咒眼」
	return Duel.IsExistingMatchingCard(c42899204.filter2,e:GetHandlerPlayer(),LOCATION_SZONE,0,1,nil)
end
-- 判断自毁触发条件：这张卡尚未处于预定破坏状态，且离场事件包含本卡当前的第一个永续对象怪兽
function c42899204.descon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsStatus(STATUS_DESTROY_CONFIRMED) then return false end
	local tc=c:GetFirstCardTarget()
	return tc and eg:IsContains(tc)
end
-- 不入连锁的自毁处理：破坏这张卡本身
function c42899204.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 以效果原因破坏这张卡（死配之咒眼）
	Duel.Destroy(e:GetHandler(),REASON_EFFECT)
end
