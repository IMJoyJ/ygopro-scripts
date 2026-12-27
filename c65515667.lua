--モーター・カイザル
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：把手卡的这张卡给对方观看才能发动。进行1只机械族·暗属性怪兽的召唤。
-- ②：以自己场上1只怪兽为对象才能发动。那只怪兽破坏。那之后，可以在自己场上把1只「马达衍生物」（机械族·地·1星·攻/守200）攻击表示特殊召唤。
local s,id,o=GetID()
-- 初始化卡片「马达帝王」：登记记述卡名「马达衍生物」(82556059)，并注册①（手卡起动，公开自身追加召唤暗机械）与②（场上起动，破坏自己1只怪兽并可选特召衍生物）两个效果
function s.initial_effect(c)
	-- 登记这张卡文本中记述了卡片密码82556059（马达衍生物）
	aux.AddCodeList(c,82556059)
	-- 这个卡名的①的效果1回合只能使用1次。①：把手卡的这张卡给对方观看才能发动。进行1只机械族·暗属性怪兽的召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"召唤"
	e1:SetCategory(CATEGORY_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.sumcost)
	e1:SetTarget(s.sumtg)
	e1:SetOperation(s.sumop)
	c:RegisterEffect(e1)
	-- 这个卡名的②的效果1回合只能使用1次。②：以自己场上1只怪兽为对象才能发动。那只怪兽破坏。那之后，可以在自己场上把1只「马达衍生物」（机械族·地·1星·攻/守200）攻击表示特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"破坏"
	e2:SetCategory(CATEGORY_DESTROY|CATEGORY_SPECIAL_SUMMON|CATEGORY_TOKEN)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,id+o)
	e2:SetTarget(s.destg)
	e2:SetOperation(s.desop)
	c:RegisterEffect(e2)
end
-- ①效果的发动代价检查：发动前确认这张卡在手卡中尚未处于公开状态（以展示给对方观看）
function s.sumcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return not e:GetHandler():IsPublic() end
end
-- 定义可召唤怪兽的过滤函数：必须是机械族·暗属性怪兽，且满足忽略通常召唤次数限制后可进行通常召唤的条件
function s.sumfilter(c)
	return c:IsRace(RACE_MACHINE) and c:IsAttribute(ATTRIBUTE_DARK) and c:IsSummonable(true,nil)
end
-- ①效果的发动前检查及操作信息登记：确认手卡或自己场上存在可召唤的机械族·暗属性怪兽，并登记召唤操作信息
function s.sumtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查自己手卡或场上是否存在至少1只满足sumfilter条件的怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(s.sumfilter,tp,LOCATION_HAND+LOCATION_MZONE,0,1,nil) end
	-- 设置当前连锁的召唤操作信息，预计进行1只怪兽的通常召唤
	Duel.SetOperationInfo(0,CATEGORY_SUMMON,nil,1,0,0)
end
-- 执行①效果处理：从自己手卡或场上选择1只满足sumfilter的机械族·暗属性怪兽，忽略通常召唤次数限制将其召唤
function s.sumop(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己(tp)发送选择提示：请选择要召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SUMMON)  --"请选择要召唤的卡"
	-- 从自己手卡或场上选择1只满足sumfilter的怪兽，并取得该卡片对象tc
	local tc=Duel.SelectMatchingCard(tp,s.sumfilter,tp,LOCATION_HAND+LOCATION_MZONE,0,1,1,nil):GetFirst()
	if tc then
		-- 让玩家tp忽略通常召唤次数限制对怪兽tc进行通常召唤
		Duel.Summon(tp,tc,true,nil)
	end
end
-- ②效果的取对象及发动前检查：卡文限定「以自己场上1只怪兽为对象」，但if chkc分支漏写了chkc:IsControler(tp)【脚本缺陷/YGO304】，在对象转移时可能错误选中对方怪兽；同时chk==0与SelectTarget传入了多余参数tp（aux.TRUE不接收额外参数，无实际影响）
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	-- 【脚本缺陷/YGO304】对象转移校验漏写了控制者限定chkc:IsControler(tp)，与卡文「以自己场上1只怪兽为对象」及同函数第50/52行单侧LOCATION_MZONE,0矛盾。若被转移对象的效果触发chkc分支，将允许错误地把对方怪兽选为对象并破坏。应改为：if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) end。
	if chkc then return chkc:IsLocation(LOCATION_MZONE) end
	-- 发动前检查自己怪兽区是否存在至少1只可作为对象的怪兽
	if chk==0 then return Duel.IsExistingTarget(aux.TRUE,tp,LOCATION_MZONE,0,1,nil,tp) end
	-- 向自己(tp)发送选择提示：请选择要破坏的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 从自己怪兽区选择1只怪兽作为对象并记录到g中
	local g=Duel.SelectTarget(tp,aux.TRUE,tp,LOCATION_MZONE,0,1,1,nil,tp)
	-- 设置当前连锁的破坏操作信息，预计破坏所选对象怪兽g（1只）
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
end
-- 执行②效果处理：若对象仍与本效果关联且为怪兽，则将其破坏；成功破坏后若能特殊召唤马达衍生物且玩家选择「是」，则在BreakEffect后攻击表示特殊召唤1只马达衍生物
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次连锁所选取的对象怪兽tc
	local tc=Duel.GetFirstTarget()
	-- 确认对象tc仍与本效果关联且为怪兽类型，尝试以效果破坏tc并判断是否破坏成功
	if tc:IsRelateToEffect(e) and tc:IsType(TYPE_MONSTER) and Duel.Destroy(tc,REASON_EFFECT)~=0
		-- 检查玩家tp是否可以以攻击表示特殊召唤「马达衍生物」（机械族·地属性·1星·攻守200）
		and Duel.IsPlayerCanSpecialSummonMonster(tp,id+o,0,TYPES_TOKEN_MONSTER,200,200,1,RACE_MACHINE,ATTRIBUTE_EARTH,POS_FACEUP_ATTACK,tp,0)
		-- 弹出提示询问玩家tp是否要特殊召唤衍生物
		and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then  --"是否特殊召唤衍生物？"
			-- 中断当前效果处理(Duel.BreakEffect)，使特殊召唤衍生物与破坏怪兽视为不同时发生
			Duel.BreakEffect()
			-- 为玩家tp创建1只「马达衍生物」(id+o)的卡片对象
			local token=Duel.CreateToken(tp,id+o)
			-- 将创建的马达衍生物以表侧攻击表示特殊召唤到自己场上
			Duel.SpecialSummon(token,0,tp,tp,false,false,POS_FACEUP_ATTACK)
	end
end
