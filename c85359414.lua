--氷岩魔獣
-- 效果：
-- 1回合只有1次在自己的主要阶段可以当作装备卡使用给自己的「灼岩魔兽」装备，或者把装备解除以表侧攻击表示特殊召唤。只在这个效果当作装备卡使用时，装备怪兽对对方造成战斗伤害的场合，破坏场上1张里侧表示的魔法或者陷阱卡。（1只怪兽可以装备的同盟最多1张。装备怪兽被战斗破坏的场合，作为代替把这张卡破坏。）
function c85359414.initial_effect(c)
	-- 1回合只有1次在自己的主要阶段可以当作装备卡使用给自己的「灼岩魔兽」装备，
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(85359414,0))  --"装备"
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTarget(c85359414.eqtg)
	e1:SetOperation(c85359414.eqop)
	c:RegisterEffect(e1)
	-- 或者把装备解除以表侧攻击表示特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(85359414,1))  --"特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_SZONE)
	-- e2 的发动条件：仅在这张卡处于同盟装备状态（aux.IsUnionState）时才可发动解除装备并特殊召唤
	e2:SetCondition(aux.IsUnionState)
	e2:SetTarget(c85359414.sptg)
	e2:SetOperation(c85359414.spop)
	c:RegisterEffect(e2)
	-- 只在这个效果当作装备卡使用时，装备怪兽对对方造成战斗伤害的场合，破坏场上1张里侧表示的魔法或者陷阱卡。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(85359414,2))  --"破坏"
	e3:SetCategory(CATEGORY_DESTROY)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCode(EVENT_BATTLE_DAMAGE)
	e3:SetCondition(c85359414.descon)
	e3:SetTarget(c85359414.destg)
	e3:SetOperation(c85359414.desop)
	c:RegisterEffect(e3)
	-- （装备怪兽被战斗破坏的场合，作为代替把这张卡破坏。）
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_EQUIP)
	e4:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
	e4:SetCode(EFFECT_DESTROY_SUBSTITUTE)
	-- e4 的适用条件：仅在这张卡处于同盟装备状态时才代替装备怪兽被战斗破坏
	e4:SetCondition(aux.IsUnionState)
	e4:SetValue(c85359414.repval)
	c:RegisterEffect(e4)
	-- （1只怪兽可以装备的同盟最多1张。）限定本卡作为同盟怪兽只能装备给「灼岩魔兽」
	local e5=Effect.CreateEffect(c)
	e5:SetType(EFFECT_TYPE_SINGLE)
	e5:SetCode(EFFECT_UNION_LIMIT)
	e5:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e5:SetValue(c85359414.eqlimit)
	c:RegisterEffect(e5)
end
c85359414.old_union=true
-- 代破判定函数：仅在破坏原因包含战斗破坏（REASON_BATTLE）时代替破坏
function c85359414.repval(e,re,r,rp)
	return bit.band(r,REASON_BATTLE)~=0
end
-- 装备对象限制函数：只允许装备给卡名为「灼岩魔兽」（59364406）的怪兽
function c85359414.eqlimit(e,c)
	return c:IsCode(59364406)
end
-- 装备目标过滤函数：判定怪兽是否为表侧表示的「灼岩魔兽」且当前未装备同盟怪兽
function c85359414.filter(c)
	return c:IsFaceup() and c:IsCode(59364406) and c:GetUnionCount()==0
end
-- e1 的 Target 回调：检测本回合未使用过同盟切换效果、魔陷区有空位且自己场上存在除自身外可装备的「灼岩魔兽」
function c85359414.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【脚本缺陷（YGO304）】对象转移校验 if chkc 中缺少自身排除条件 chkc~=e:GetHandler()，与下方 Duel.IsExistingTarget / Duel.SelectTarget 排除自身不一致；当本卡卡名被改写为「灼岩魔兽」时，「暗迁士」等转对象效果可能将装备对象非法转移至本卡自身，建议补上 and chkc~=e:GetHandler()
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c85359414.filter(chkc) end
	-- 发动检测时确认本卡本回合未发动过同盟装备/特招效果（FlagEffect==0）且自己魔法与陷阱区域有空位
	if chk==0 then return e:GetHandler():GetFlagEffect(85359414)==0 and Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 发动检测时确认自己怪兽区域存在至少1只除自身外满足条件的「灼岩魔兽」
		and Duel.IsExistingTarget(c85359414.filter,tp,LOCATION_MZONE,0,1,e:GetHandler()) end
	-- 向己方玩家发送选择提示「请选择要装备的卡」
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 从自己怪兽区域选择1只除自身外满足条件的「灼岩魔兽」作为装备对象
	local g=Duel.SelectTarget(tp,c85359414.filter,tp,LOCATION_MZONE,0,1,1,e:GetHandler())
	-- 设置当前连锁的操作信息：将这张卡装备给目标怪兽
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,g,1,0,0)
	e:GetHandler():RegisterFlagEffect(85359414,RESET_EVENT+0x7e0000+RESET_PHASE+PHASE_END,0,1)
end
-- e1 的 Operation 回调：若对象无效则将自身送去墓地，否则将这张卡作为装备卡装备给目标怪兽并赋予同盟状态
function c85359414.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动时指定的目标「灼岩魔兽」
	local tc=Duel.GetFirstTarget()
	if not c:IsRelateToEffect(e) or c:IsFacedown() then return end
	if not tc:IsRelateToEffect(e) or not c85359414.filter(tc) then
		-- 当对象离场或不满足装备条件时，以效果将这张卡自身送去墓地
		Duel.SendtoGrave(c,REASON_EFFECT)
		return
	end
	-- 尝试将这张卡以自身原有表示形式装备给目标怪兽，失败则终止
	if not Duel.Equip(tp,c,tc,false) then return end
	-- 为这张卡添加同盟怪兽装备状态
	aux.SetUnionState(c)
end
-- e2 的 Target 回调：检测本回合未使用过同盟切换效果、自己怪兽区有空位且自身可以表侧攻击表示特殊召唤
function c85359414.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检测时确认本卡本回合未发动过同盟装备/特招效果且自己怪兽区域至少有1个空位
	if chk==0 then return e:GetHandler():GetFlagEffect(85359414)==0 and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,true,false,POS_FACEUP_ATTACK) end
	-- 向对方提示己方玩家选择发动了本卡的解除装备特殊召唤效果
	Duel.Hint(HINT_OPSELECTED,1-tp,e:GetDescription())
	-- 设置当前连锁的操作信息：将这张卡自身特殊召唤
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
	e:GetHandler():RegisterFlagEffect(85359414,RESET_EVENT+0x7e0000+RESET_PHASE+PHASE_END,0,1)
end
-- e2 的 Operation 回调：若仍与效果有联系，则解除装备并以表侧攻击表示特殊召唤到自己场上
function c85359414.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 将这张卡自身以表侧攻击表示（POS_FACEUP_ATTACK）特殊召唤到自己场上
	Duel.SpecialSummon(c,0,tp,tp,true,false,POS_FACEUP_ATTACK)
end
-- e3 的发动条件：处于同盟装备状态、受到战斗伤害的玩家为对方（ep~=tp）且造成伤害的怪兽为装备怪兽
function c85359414.descon(e,tp,eg,ep,ev,re,r,rp)
	-- 判定自身处于同盟状态、伤害由对方承受且造成战斗伤害的怪兽是当前装备怪兽
	return aux.IsUnionState(e) and ep~=tp and eg:GetFirst()==e:GetHandler():GetEquipTarget()
end
-- 破坏目标过滤函数：判定魔陷区的卡片是否为里侧表示
function c85359414.desfilter(c)
	return c:IsFacedown()
end
-- e3 的 Target 回调（必发）：选择双方魔法与陷阱区域1张里侧表示的魔法·陷阱卡作为破坏对象
function c85359414.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_SZONE) and c85359414.desfilter(chkc) end
	if chk==0 then return true end
	-- 向己方玩家发送选择提示「请选择要破坏的卡」
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 从双方魔法与陷阱区域选择1张里侧表示卡作为破坏对象
	local g=Duel.SelectTarget(tp,c85359414.desfilter,tp,LOCATION_SZONE,LOCATION_SZONE,1,1,nil)
	-- 设置当前连锁的操作信息：将选中的里侧表示卡破坏
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,g:GetCount(),0,0)
end
-- e3 的 Operation 回调：若对象仍为里侧表示且与效果有联系，则以效果将其破坏
function c85359414.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的破坏对象卡
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsFacedown() and tc:IsRelateToEffect(e) then
		-- 以效果破坏选中的里侧表示魔法或陷阱卡
		Duel.Destroy(tc,REASON_EFFECT)
	end
end
