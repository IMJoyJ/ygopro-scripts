--機動砲塁 パワー・ホールド
-- 效果：
-- ①：这张卡发动后变成效果怪兽（机械族·地·4星·攻0/守2000）在怪兽区域特殊召唤。那之后，可以从手卡·卡组选1只机械族·4星的「零件」怪兽当作装备卡使用给这张卡装备。这张卡也当作陷阱卡使用。
-- ②：这张卡的效果特殊召唤的这张卡的攻击力上升这张卡的效果装备的怪兽的攻击力2倍的数值。
function c35100834.initial_effect(c)
	-- ①：这张卡发动后变成效果怪兽（机械族·地·4星·攻0/守2000）在怪兽区域特殊召唤。那之后，可以从手卡·卡组选1只机械族·4星的「零件」怪兽当作装备卡使用给这张卡装备。这张卡也当作陷阱卡使用。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(c35100834.target)
	e1:SetOperation(c35100834.activate)
	c:RegisterEffect(e1)
	-- ②：这张卡的效果特殊召唤的这张卡的攻击力上升这张卡的效果装备的怪兽的攻击力2倍的数值。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetCode(EFFECT_UPDATE_ATTACK)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCondition(c35100834.atkcon)
	e2:SetValue(c35100834.atkval)
	c:RegisterEffect(e2)
end
-- 陷阱发动时的检查函数：确认在发动时点、自己怪兽区有空位且可将这张卡作为效果陷阱怪兽（守备力 2000）特殊召唤
function c35100834.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:IsCostChecked()
		-- 检查自己怪兽区是否存在至少 1 个空位
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查玩家 tp 能否将这张卡作为机械族·地·4星·攻0/守2000 的效果陷阱怪兽特殊召唤
		and Duel.IsPlayerCanSpecialSummonMonster(tp,35100834,0,TYPES_EFFECT_TRAP_MONSTER,0,2000,4,RACE_MACHINE,ATTRIBUTE_EARTH) end
	-- 设置操作信息：预计特殊召唤这张卡自身（1 只）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- 装备怪兽过滤函数：筛选机械族·4星·「零件」(0x51) 字段且可在场上表侧唯一存在的怪兽（注意：遗漏了 not c:IsForbidden() 校验，详见第 41 行诊断）
function c35100834.eqfilter(c,tp)
	return c:IsRace(RACE_MACHINE) and c:IsLevel(4) and c:IsSetCard(0x51) and c:CheckUniqueOnField(tp)
end
-- ①效果的处理函数：将自身作为陷阱怪兽特殊召唤，成功后可选从手卡·卡组选 1 只 4 星机械族「零件」怪兽装备给自身
function c35100834.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 重新检查是否可将自身作为陷阱怪兽特殊召唤（小缺陷：此处守备力参数误写为 0，与卡文及第 25 行 target 中的 2000 不一致）
	if not Duel.IsPlayerCanSpecialSummonMonster(tp,35100834,0,TYPES_EFFECT_TRAP_MONSTER,0,0,4,RACE_MACHINE,ATTRIBUTE_EARTH) then return end
	c:AddMonsterAttribute(TYPE_EFFECT+TYPE_TRAP)
	-- 以 SUMMON_VALUE_SELF 标识将自身作为表侧表示怪兽特殊召唤到自己怪兽区，失败则返回
	if Duel.SpecialSummon(c,SUMMON_VALUE_SELF,tp,tp,true,false,POS_FACEUP)==0 then return end
	-- 获取自己手卡和卡组中满足条件的机械族·4星「零件」怪兽组 g
	local g=Duel.GetMatchingGroup(c35100834.eqfilter,tp,LOCATION_HAND+LOCATION_DECK,0,nil,tp)
	-- 若存在可装备怪兽、自己魔陷区有空位且玩家选择装备，则进入后续装备处理
	if g:GetCount()>0 and Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and Duel.SelectYesNo(tp,aux.Stringid(35100834,0)) then  --"是否装备？"
		-- 中断当前效果，使之后的装备处理与前面的特殊召唤自身视为不同时处理
		Duel.BreakEffect()
		-- 提示玩家 tp 选择要装备的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
		local tc=g:Select(tp,1,1,nil):GetFirst()
		-- 将选中的「零件」怪兽 tc 作为装备卡装备给自身 c。【真实缺陷/YGO382】手卡·卡组（场外）的卡经 Duel.Equip 置入场上作为装备卡时，eqfilter 与此处均缺少 not tc:IsForbidden() 校验。根据 ocgcore 的 field::equip（operations.cpp:1364），底层不检查 STATUS_FORBIDDEN，可能导致受「禁止令」等效果宣言的怪兽被非法装备到场上（违背禁止令裁定 fid=14185/14310）。应在 eqfilter 中补充 not c:IsForbidden()。
		Duel.Equip(tp,tc,c)
		-- 为装备的「零件」怪兽注册不可无效的装备对象限制（仅限这张卡）及用于②效果统计的标识 35100834
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_EQUIP_LIMIT)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		e1:SetValue(c35100834.eqlimit)
		tc:RegisterEffect(e1,true)
		tc:RegisterFlagEffect(35100834,RESET_EVENT+RESETS_STANDARD,0,0)
	end
end
-- 装备限制判定函数：返回装备目标 c 是否为本效果的创建者（即「机动炮垒 强力堡垒」）
function c35100834.eqlimit(e,c)
	return e:GetOwner()==c
end
-- ②效果的适用条件：检查这张卡是否是通过自身①效果（SUMMON_VALUE_SELF）特殊召唤出来的
function c35100834.atkcon(e)
	return e:GetHandler():GetSummonType()==SUMMON_TYPE_SPECIAL+SUMMON_VALUE_SELF
end
-- ②效果的攻击力加成计算函数：遍历自身装备的所有带 35100834 标识的卡片，累加其当前攻击力的 2 倍作为上升值
function c35100834.atkval(e,c)
	local atk=0
	local g=c:GetEquipGroup()
	local tc=g:GetFirst()
	while tc do
		if tc:GetFlagEffect(35100834)~=0 and tc:GetAttack()>=0 then
			atk=atk+tc:GetAttack()*2
		end
		tc=g:GetNext()
	end
	return atk
end
