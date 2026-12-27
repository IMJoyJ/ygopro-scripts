--ミスフォーチュン
-- 效果：
-- 选择对方场上表侧表示存在的1只怪兽发动。给与对方基本分选择的怪兽的原本攻击力一半的伤害。使用这个效果的回合，自己的怪兽不能攻击。
function c1036974.initial_effect(c)
	-- 选择对方场上表侧表示存在的1只怪兽发动。给与对方基本分选择的怪兽的原本攻击力一半的伤害。使用这个效果的回合，自己的怪兽不能攻击。（注：脚本缺陷 YGO402——e1 注册时漏写了 e1:SetCategory(CATEGORY_DAMAGE)）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCost(c1036974.cost)
	e1:SetTarget(c1036974.target)
	e1:SetOperation(c1036974.activate)
	c:RegisterEffect(e1)
end
-- 发动代价函数：检查本回合自己尚未进行过攻击，并施加直到结束阶段自己怪兽不能攻击的誓约限制。
function c1036974.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查发动玩家本回合的攻击次数是否为 0，确保使用此卡的回合不能先攻击再发动。
	if chk==0 then return Duel.GetActivityCount(tp,ACTIVITY_ATTACK)==0 end
	-- 使用这个效果的回合，自己的怪兽不能攻击。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_ATTACK)
	e1:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE+EFFECT_FLAG_OATH)
	e1:SetTargetRange(LOCATION_MZONE,0)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 将禁止攻击的场地持续誓约效果注册给发动玩家，持续到回合结束。
	Duel.RegisterEffect(e1,tp)
end
-- 对象过滤函数：筛选表侧表示且原本攻击力大于 0 的怪兽。
function c1036974.filter(c)
	return c:IsFaceup() and c:GetBaseAttack()>0
end
-- 取对象函数：确认对方场上存在原本攻击力大于 0 的表侧表示怪兽，选择 1 只为对象并登记伤害操作信息。
function c1036974.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) and c1036974.filter(chkc) end
	-- 发动检查：确认对方场上至少存在 1 只表侧表示且原本攻击力大于 0 的怪兽。
	if chk==0 then return Duel.IsExistingTarget(c1036974.filter,tp,0,LOCATION_MZONE,1,nil) end
	-- 向发动玩家显示选择表侧表示的卡的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让发动玩家选择对方场上 1 只表侧表示且原本攻击力大于 0 的怪兽作为对象。
	local g=Duel.SelectTarget(tp,c1036974.filter,tp,0,LOCATION_MZONE,1,1,nil)
	-- 设置操作信息：预计给与对方该对象怪兽原本攻击力一半（向下取整）的效果伤害。
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,math.floor(g:GetFirst():GetBaseAttack()/2))
end
-- 效果处理函数：若对象怪兽仍为表侧表示且与效果有关联，则给与对方其原本攻击力一半的伤害。
function c1036974.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的唯一对象怪兽。
	local tc=Duel.GetFirstTarget()
	if tc:IsFaceup() and tc:IsRelateToEffect(e) then
		-- 真实脚本缺陷 YGO402：效果处理中调用了 Duel.Damage 给与对方伤害且 target 中已登记 CATEGORY_DAMAGE 操作信息，但 e1 初始化时漏写了 e1:SetCategory(CATEGORY_DAMAGE)，导致依赖 GetCategory 判定效果分类的相关逻辑可能无法正确识别此卡为伤害效果。
		Duel.Damage(1-tp,math.floor(tc:GetBaseAttack()/2),REASON_EFFECT)
	end
end
