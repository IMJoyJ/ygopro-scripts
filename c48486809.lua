--ハネクリボー LV6
-- 效果：
-- 这个卡名在规则上也当作「元素英雄」卡、「至爱」卡使用。这张卡不能通常召唤。「羽翼栗子球 LV6」1回合1次在把自己的手卡·场上（表侧表示）·墓地1只「元素英雄」融合怪兽或「羽翼栗子球」除外的场合才能从手卡·墓地特殊召唤。
-- ①：对方怪兽的攻击宣言时或者对方把场上的怪兽的效果发动时，把这张卡解放才能发动。那1只怪兽破坏，给与对方那个原本攻击力数值的伤害。
local s,id,o=GetID()
-- 初始化卡片效果：开启苏生限制，注册禁止常规特召的e1、从手卡·墓地除外素材特召自身的程序e2，以及①的破坏并烧血效果（e3对应攻击宣言、e4克隆对应对方场上怪兽效果发动）
function s.initial_effect(c)
	c:EnableReviveLimit()
	-- 这张卡不能通常召唤。（规则上当作「元素英雄」「至爱」卡使用由卡片数据库字段实现；e1与EnableReviveLimit共同限定只能按自身方式特殊召唤）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetCode(EFFECT_SPSUMMON_CONDITION)
	c:RegisterEffect(e1)
	-- 「羽翼栗子球 LV6」1回合1次在把自己的手卡·场上（表侧表示）·墓地1只「元素英雄」融合怪兽或「羽翼栗子球」除外的场合才能从手卡·墓地特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_SPSUMMON_PROC)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e2:SetRange(LOCATION_HAND+LOCATION_GRAVE)
	e2:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e2:SetCondition(s.spcon)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
	-- ①：对方怪兽的攻击宣言时或者对方把场上的怪兽的效果发动时，把这张卡解放才能发动。那1只怪兽破坏，给与对方那个原本攻击力数值的伤害。（e3处理对方怪兽攻击宣言时的分支，e4克隆注册对方场上怪兽效果发动时的分支）
	local e3=Effect.CreateEffect(c)
	e3:SetCategory(CATEGORY_DESTROY+CATEGORY_DAMAGE)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_ATTACK_ANNOUNCE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCondition(s.descon)
	e3:SetCost(s.descost)
	e3:SetTarget(s.destg)
	e3:SetOperation(s.desop)
	c:RegisterEffect(e3)
	local e4=e3:Clone()
	e4:SetType(EFFECT_TYPE_QUICK_O)
	e4:SetCode(EVENT_CHAINING)
	e4:SetCondition(s.descon2)
	e4:SetTarget(s.destg2)
	e4:SetOperation(s.desop2)
	c:RegisterEffect(e4)
end
s.lvup={id}
-- 定义自身特殊召唤手续的代价过滤函数：检查是否为「羽翼栗子球」或「元素英雄」融合怪兽、处于表侧或非公开区域除外可满足条件、可作为代价除外且离场后tp方有可用怪兽区
function s.spfilter(c,tp)
	return (c:IsCode(57116033) or c:IsSetCard(0x3008) and c:IsType(TYPE_FUSION))
		-- 检查卡片处于表侧表示或手卡·墓地（IsFaceupEx）、可作为代价除外，并且该卡离开后tp方至少有1个可用怪兽区
		and c:IsFaceupEx() and c:IsAbleToRemoveAsCost() and Duel.GetMZoneCount(tp,c)>0
end
-- 自身特殊召唤手续的可行性检查函数：确认控制者tp的手卡·场上·墓地存在满足s.spfilter且不是本卡自身的怪兽
function s.spcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	-- 检查自己（tp）墓地·场上·手卡是否存在至少1张满足s.spfilter的卡（此处已正确传入tp，排除自身c；另据官方FAQ cid=19719，从自己场上除外时只能除外怪兽区的怪兽，不能除外魔陷区的怪兽卡，此处用LOCATION_ONFIELD而非LOCATION_MZONE存在轻微裁定偏差）
	return Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_GRAVE+LOCATION_ONFIELD+LOCATION_HAND,0,1,c,tp)
end
-- 自身特殊召唤手续的执行函数（spop）：选择1只满足条件的怪兽并以代价方式表侧除外（注意第52行存在漏传tp的LUA110真实缺陷，且使用了LOCATION_ONFIELD而非LOCATION_MZONE）
function s.spop(e,tp,eg,ep,ev,re,r,rp,c)
	-- 向自己玩家发送提示消息，提示选择要除外的卡片
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 【真实缺陷 / LUA110】让玩家tp从墓地·场上·手卡选择1只满足s.spfilter的卡作为除外代价，但漏传了额外参数tp（应为Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_GRAVE+LOCATION_MZONE+LOCATION_HAND,0,1,1,c,tp)）。经核实ocgcore libduel.cpp:1976，Duel.GetMZoneCount(nil,c)会用lua_tointeger将nil转为0（玩家0），导致tp=1时误检查玩家0而非自身的可用怪兽区：若玩家1格满而玩家0有空位，会误放行无法腾出格子的手卡/墓地/魔陷区卡；若玩家0格满而玩家1有空位，则会令手卡/墓地/魔陷区的合法代价卡变得不可选。另据官方FAQ cid=19719，此处LOCATION_ONFIELD也误包含了魔陷区怪兽卡，应改为LOCATION_MZONE
	local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_GRAVE+LOCATION_ONFIELD+LOCATION_HAND,0,1,1,c)
	-- 将所选怪兽以表侧表示、代价原因（REASON_COST）除外
	Duel.Remove(g,POS_FACEUP,REASON_COST)
end
-- 定义e3（攻击宣言分支）的发动条件函数：仅在对方回合才能发动
function s.descon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前回合玩家不是效果控制者自己（tp）
	return tp~=Duel.GetTurnPlayer()
end
-- 定义①效果（e3/e4共用）的发动代价函数：检查自身能否解放并将其解放
function s.descost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsReleasable() end
	-- 将这张卡自身作为代价（REASON_COST）解放
	Duel.Release(e:GetHandler(),REASON_COST)
end
-- 定义e3（攻击宣言分支）的发动目标与操作信息函数：检查攻击怪兽能否被破坏并登记破坏与伤害信息
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取当前进行攻击宣言的对方怪兽tc
	local tc=Duel.GetAttacker()
	if chk==0 then return tc:IsDestructable() end
	-- 登记效果处理信息：预计破坏攻击怪兽tc（1只）
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,tc,1,0,0)
	if tc:GetTextAttack()>0 then
		-- 若攻击怪兽的卡面原本攻击力大于0，登记预计给与对方（1-tp）对应数值的伤害信息
		Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,tc:GetTextAttack())
	end
end
-- 定义e3（攻击宣言分支）的效果处理函数：破坏仍处于战斗关联中的攻击怪兽并造成其原本攻击力数值的伤害
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次攻击宣言的怪兽tc
	local tc=Duel.GetAttacker()
	-- 确认攻击怪兽tc仍与此次战斗关联，将其以效果原因破坏成功，且其卡面原本攻击力大于0
	if tc:IsRelateToBattle() and Duel.Destroy(tc,REASON_EFFECT)>0 and tc:GetTextAttack()>0 then
		-- 给与对方（1-tp）等同于tc卡面原本攻击力数值的效果伤害
		Duel.Damage(1-tp,tc:GetTextAttack(),REASON_EFFECT)
	end
end
-- 定义e4（怪兽效果发动分支）的发动条件函数：检查是否为对方在场上发动的怪兽效果
function s.descon2(e,tp,eg,ep,ev,re,r,rp)
	-- 【误报 / 风格建议 YGO104】检查连锁发动者不是自己、效果发动卡仍在场上且与连锁关联、且为怪兽效果。经核实ocgcore processor.cpp:4286，EVENT_CHAINING传入的rp恒为clit.triggering_player（0或1），不会为PLAYER_NONE，因此此处rp~=tp在实际对局中不会误判；改写为rp==1-tp属于更稳健的防御性写法
	return rp~=tp and re:GetHandler():IsOnField() and re:GetHandler():IsRelateToEffect(re) and re:IsActiveType(TYPE_MONSTER)
end
-- 定义e4（怪兽效果发动分支）的发动目标与操作信息函数：检查对方发动效果的怪兽能否被破坏并登记操作信息
function s.destg2(e,tp,eg,ep,ev,re,r,rp,chk)
	local tc=re:GetHandler()
	if chk==0 then return tc:IsDestructable() end
	-- 登记效果处理信息：预计破坏对方连锁效果的发动源怪兽tc（1只）
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,tc,1,0,0)
	-- 若发动源怪兽卡面原本攻击力大于0，登记预计给与对方（1-tp）伤害的操作信息（参数数值写成0而非tc:GetTextAttack()，属轻微细节瑕疵）
	if math.max(0,tc:GetTextAttack())>0 then Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,0) end
end
-- 定义e4（怪兽效果发动分支）的效果处理函数：若对方怪兽仍与连锁关联且位于怪兽区，则破坏并造成其原本攻击力数值的伤害（注：未含EFFECT_FLAG_DAMAGE_STEP符合官方FAQ「伤害步骤不能发动」）
function s.desop2(e,tp,eg,ep,ev,re,r,rp)
	local tc=re:GetHandler()
	if tc:IsRelateToEffect(re) and tc:IsLocation(LOCATION_MZONE)
		-- 确认对方怪兽tc被效果破坏成功且其卡面原本攻击力大于0
		and Duel.Destroy(tc,REASON_EFFECT)>0 and tc:GetTextAttack()>0 then
		-- 给与对方（1-tp）等同于tc卡面原本攻击力数值的效果伤害
		Duel.Damage(1-tp,tc:GetTextAttack(),REASON_EFFECT)
	end
end
