--双龍降臨
-- 效果：
-- 对方的超量怪兽的直接攻击宣言时才能发动。从额外卡组把1只龙族·光属性的超量怪兽表侧攻击表示特殊召唤，攻击对象转移为那只怪兽进行伤害计算。这个效果特殊召唤的怪兽的攻击力变成和攻击怪兽的攻击力相同数值，效果无效化。「双龙降临」在1回合只能发动1张。
function c13166648.initial_effect(c)
	-- 对方的超量怪兽的直接攻击宣言时才能发动。从额外卡组把1只龙族·光属性的超量怪兽表侧攻击表示特殊召唤，攻击对象转移为那只怪兽进行伤害计算。这个效果特殊召唤的怪兽的攻击力变成和攻击怪兽的攻击力相同数值，效果无效化。「双龙降临」在1回合只能发动1张。（缺陷：e3的EFFECT_DISABLE_EFFECT漏设SetValue(RESET_TURN_SET)，详见第49行）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_ATTACK_ANNOUNCE)
	e1:SetCountLimit(1,13166648+EFFECT_COUNT_CODE_OATH)
	e1:SetCondition(c13166648.condition)
	e1:SetTarget(c13166648.target)
	e1:SetOperation(c13166648.activate)
	c:RegisterEffect(e1)
end
-- 发动条件函数：判断攻击宣言的怪兽是否为对方的超量怪兽且为直接攻击。
function c13166648.condition(e,tp,eg,ep,ev,re,r,rp)
	local tc=eg:GetFirst()
	-- 检查攻击者tc为超量怪兽（TYPE_XYZ）、控制者为对方（1-tp），且当前没有攻击对象（Duel.GetAttackTarget()==nil，即直接攻击）。
	return tc:IsType(TYPE_XYZ) and tc:IsControler(1-tp) and Duel.GetAttackTarget()==nil
end
-- 过滤函数：筛选额外卡组中可表侧攻击表示特殊召唤且有可用额外怪兽区格子的龙族·光属性超量怪兽。
function c13166648.filter(c,e,tp)
	return c:IsRace(RACE_DRAGON) and c:IsAttribute(ATTRIBUTE_LIGHT) and c:IsType(TYPE_XYZ)
		-- 检查该怪兽可被玩家tp以表侧攻击表示特殊召唤，且存在供该怪兽从额外卡组出场的可用区域。
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_ATTACK) and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
end
-- target函数：确认额外卡组存在符合条件的怪兽并登记特殊召唤操作信息。
function c13166648.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动时检查自己额外卡组是否存在满足filter条件的龙族·光属性超量怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(c13166648.filter,tp,LOCATION_EXTRA,0,1,nil,e,tp) end
	-- 向引擎声明本次效果将从自己额外卡组（LOCATION_EXTRA）特殊召唤1只怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- 效果处理函数：特殊召唤符合条件的超量怪兽，同步攻击力并无效其效果，最后强制令攻击怪兽与其进行伤害计算。
function c13166648.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 向玩家提示“请选择要特殊召唤的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从自己额外卡组选择1只满足filter条件的怪兽。
	local g=Duel.SelectMatchingCard(tp,c13166648.filter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp)
	local tc=g:GetFirst()
	local ss=false
	-- 获取此次战斗中发起攻击的对方怪兽。
	local a=Duel.GetAttacker()
	-- 使用分解步骤将选中的怪兽tc表侧攻击表示特殊召唤到自己场上，以便在Complete前施加攻击力与无效化效果。
	if tc and Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP_ATTACK) then
		ss=true
		if a:IsRelateToBattle() and a:IsFaceup() then
			-- 这个效果特殊召唤的怪兽的攻击力变成和攻击怪兽的攻击力相同数值。
			local e1=Effect.CreateEffect(e:GetHandler())
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_SET_ATTACK)
			e1:SetValue(a:GetAttack())
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(e1)
			-- 这个效果特殊召唤的怪兽的效果无效化（针对怪兽自身的EFFECT_DISABLE）。
			local e2=Effect.CreateEffect(e:GetHandler())
			e2:SetType(EFFECT_TYPE_SINGLE)
			e2:SetCode(EFFECT_DISABLE)
			e2:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(e2)
			-- 这个效果特殊召唤的怪兽的效果无效化（针对发动效果的EFFECT_DISABLE_EFFECT；缺陷：漏设SetValue(RESET_TURN_SET)）。
			local e3=Effect.CreateEffect(e:GetHandler())
			e3:SetType(EFFECT_TYPE_SINGLE)
			-- 【脚本缺陷/YGO307】e3(EFFECT_DISABLE_EFFECT)缺少e3:SetValue(RESET_TURN_SET)。依据ocgcore(processor.cpp:2067/4115)，挂有该效果的怪兽发动效果时派生的EFFECT_DISABLE_CHAIN会使用RESET_EVENT|deffect->get_value()作为重置标志；缺失RESET_TURN_SET时若该怪兽在连锁中变为里侧表示，e3本身重置但派生EFFECT_DISABLE_CHAIN不会因翻里侧而重置，仍可能错误无效该次效果。应补上e3:SetValue(RESET_TURN_SET)。
			e3:SetCode(EFFECT_DISABLE_EFFECT)
			e3:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(e3)
		end
	end
	-- 完成分解特殊召唤过程，正式结算特殊召唤相关事件。
	Duel.SpecialSummonComplete()
	if ss then
		-- 若成功特殊召唤了tc，则强令攻击怪兽a与tc进行战斗伤害计算（不产生战斗回卷）。
		Duel.CalculateDamage(a,tc)
	end
end
