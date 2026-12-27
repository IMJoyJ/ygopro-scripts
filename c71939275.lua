--死霊の残像
-- 效果：
-- 5星以上的恶魔族·不死族怪兽才能装备。这个卡名的①的效果1回合只能使用1次。
-- ①：可以从以下效果选择1个发动。
-- ●自己的手卡·场上的怪兽作为融合素材，把1只融合怪兽融合召唤。
-- ●把持有和装备怪兽相同种族·属性·攻击力的1只「多普勒衍生物」（5星·攻?/守0）在自己场上特殊召唤。
-- ②：装备怪兽和对方怪兽进行战斗的攻击宣言时才能发动。那只对方怪兽的攻击力下降装备怪兽的攻击力数值。
local s,id,o=GetID()
-- 注册卡片的全部效果：发动并装备（e1）、装备对象限制（e2）、①融合召唤（e3）、①特殊召唤衍生物（e4）及②降低攻击力（e5）。
function s.initial_effect(c)
	-- 5星以上的恶魔族·不死族怪兽才能装备。（发动并装备给目标怪兽的装备魔法基础效果）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_CONTINUOUS_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(s.target)
	e1:SetOperation(s.operation)
	c:RegisterEffect(e1)
	-- 5星以上的恶魔族·不死族怪兽才能装备。（限制本卡的合法装备对象）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_EQUIP_LIMIT)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e2:SetValue(s.eqlimit)
	c:RegisterEffect(e2)
	-- 这个卡名的①的效果1回合只能使用1次。①：可以从以下效果选择1个发动。●自己的手卡·场上的怪兽作为融合素材，把1只融合怪兽融合召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,0))  --"融合召唤"
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_FUSION_SUMMON)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCountLimit(1,id)
	e3:SetCondition(s.fcon)
	e3:SetTarget(s.ftg)
	e3:SetOperation(s.fop)
	c:RegisterEffect(e3)
	-- 这个卡名的①的效果1回合只能使用1次。①：可以从以下效果选择1个发动。●把持有和装备怪兽相同种族·属性·攻击力的1只「多普勒衍生物」（5星·攻?/守0）在自己场上特殊召唤。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,1))  --"特殊召唤衍生物"
	e4:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOKEN)
	e4:SetType(EFFECT_TYPE_IGNITION)
	e4:SetRange(LOCATION_SZONE)
	e4:SetCountLimit(1,id)
	e4:SetCondition(s.fcon)
	e4:SetTarget(s.tokentg)
	e4:SetOperation(s.tokenop)
	c:RegisterEffect(e4)
	-- ②：装备怪兽和对方怪兽进行战斗的攻击宣言时才能发动。那只对方怪兽的攻击力下降装备怪兽的攻击力数值。
	local e5=Effect.CreateEffect(c)
	e5:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e5:SetCategory(CATEGORY_ATKCHANGE)
	e5:SetCode(EVENT_ATTACK_ANNOUNCE)
	e5:SetRange(LOCATION_SZONE)
	e5:SetCondition(s.atkcon)
	e5:SetTarget(s.atktg)
	e5:SetOperation(s.atkop)
	c:RegisterEffect(e5)
end
s.fusion_effect=true
-- 装备限制判定函数：仅允许5星以上的恶魔族或不死族怪兽装备本卡。
function s.eqlimit(e,c)
	return c:IsLevelAbove(5) and c:IsRace(RACE_FIEND+RACE_ZOMBIE)
end
-- 装备对象过滤函数：判断怪兽是否为表侧表示且为5星以上的恶魔族或不死族。
function s.filter(c)
	return c:IsFaceup() and c:IsLevelAbove(5) and c:IsRace(RACE_FIEND+RACE_ZOMBIE)
end
-- ①发动装备的目标处理：检查并选择双方场上1只满足条件的表侧怪兽作为装备对象，并设置装备操作信息。
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and s.filter(chkc) end
	-- 发动条件检查：确认双方怪兽区域存在至少1只符合条件的表侧怪兽。
	if chk==0 then return Duel.IsExistingTarget(s.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	-- 向操作玩家发送选择要装备的卡的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让操作玩家从双方怪兽区域选择1只符合条件的怪兽作为装备对象。
	Duel.SelectTarget(tp,s.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
	-- 登记当前连锁的操作信息：将本卡自身作为装备操作的对象。
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,e:GetHandler(),1,0,0)
end
-- 发动装备的处理函数：若本卡与对象怪兽均仍与效果保持联系且对象为表侧表示，则将本卡装备给该怪兽。
function s.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取本次发动时选择的装备对象怪兽。
	local tc=Duel.GetFirstTarget()
	if c:IsRelateToEffect(e) and tc:IsRelateToEffect(e) and tc:IsFaceup() then
		-- 执行装备操作，将本卡作为装备卡装备给目标怪兽。
		Duel.Equip(tp,c,tc)
	end
end
-- ①的两个起动效果的发动条件：要求本卡当前正装备着怪兽。
function s.fcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetEquipTarget()
end
-- 融合素材过滤函数：排除不受当前效果影响的怪兽。
function s.filter1(c,e)
	return not c:IsImmuneToEffect(e)
end
-- 融合怪兽过滤函数：检查额外卡组的卡是否为融合怪兽、满足额外限制、可被融合特殊召唤，且能用给定素材组完成融合召唤。
function s.filter2(c,e,tp,m,f,chkf)
	return c:IsType(TYPE_FUSION) and (not f or f(c))
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false) and c:CheckFusionMaterial(m,nil,chkf)
end
-- ①融合召唤分支的目标与合法性检查：确认存在可用手卡·场上融合素材（或连锁素材效果）融合召唤的融合怪兽，并设置特殊召唤操作信息。
function s.ftg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local chkf=tp
		-- 获取玩家可用于融合召唤的手卡·场上怪兽（及受额外融合素材效果影响的卡）素材组。
		local mg1=Duel.GetFusionMaterial(tp)
		-- 检查额外卡组是否存在可用当前素材组融合召唤的融合怪兽。
		local res=Duel.IsExistingMatchingCard(s.filter2,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg1,nil,chkf)
		if not res then
			-- 检查玩家是否受到「连锁素材」类替代素材效果的影响。
			local ce=Duel.GetChainMaterial(tp)
			if ce~=nil then
				local fgroup=ce:GetTarget()
				local mg2=fgroup(ce,e,tp)
				local mf=ce:GetValue()
				-- 若常规素材无法融合，则检查使用连锁素材效果提供的素材组能否融合召唤融合怪兽。
				res=Duel.IsExistingMatchingCard(s.filter2,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg2,mf,chkf)
			end
		end
		return res
	end
	-- 向对方提示自己选择发动的是融合召唤分支效果。
	Duel.Hint(HINT_OPSELECTED,1-tp,e:GetDescription())
	-- 登记操作信息：预计从额外卡组特殊召唤1只怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- ①融合召唤分支的效果处理：从额外卡组选择1只融合怪兽，使用常规素材或连锁素材将其融合召唤并完成正规召唤程序。
function s.fop(e,tp,eg,ep,ev,re,r,rp)
	local chkf=tp
	-- 获取融合素材组并过滤掉不受当前效果影响的怪兽。
	local mg1=Duel.GetFusionMaterial(tp):Filter(s.filter1,nil,e)
	-- 获取当前可用常规素材融合召唤的额外卡组融合怪兽组。
	local sg1=Duel.GetMatchingGroup(s.filter2,tp,LOCATION_EXTRA,0,nil,e,tp,mg1,nil,chkf)
	local mg2=nil
	local sg2=nil
	-- 再次获取玩家受到的连锁素材效果（若有）。
	local ce=Duel.GetChainMaterial(tp)
	if ce~=nil then
		local fgroup=ce:GetTarget()
		mg2=fgroup(ce,e,tp)
		local mf=ce:GetValue()
		-- 若存在连锁素材效果，计算其可用于融合召唤的额外卡组融合怪兽组。
		sg2=Duel.GetMatchingGroup(s.filter2,tp,LOCATION_EXTRA,0,nil,e,tp,mg2,mf,chkf)
	end
	if sg1:GetCount()>0 or (sg2~=nil and sg2:GetCount()>0) then
		local sg=sg1:Clone()
		if sg2 then sg:Merge(sg2) end
		-- 向操作玩家发送选择要特殊召唤的怪兽的提示信息。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		local tg=sg:Select(tp,1,1,nil)
		local tc=tg:GetFirst()
		-- 若所选融合怪兽可用常规素材融合，且玩家不使用连锁素材效果，则走常规融合分支。
		if sg1:IsContains(tc) and (sg2==nil or not sg2:IsContains(tc) or not (ce~=nil and Duel.SelectYesNo(tp,ce:GetDescription()))) then
			-- 让玩家从常规素材组中选择该融合怪兽所需的融合素材。
			local mat1=Duel.SelectFusionMaterial(tp,tc,mg1,nil,chkf)
			tc:SetMaterial(mat1)
			-- 将所选融合素材作为效果·融合素材送去墓地。
			Duel.SendtoGrave(mat1,REASON_EFFECT+REASON_MATERIAL+REASON_FUSION)
			-- 中断当前效果处理，使素材送墓与后续融合特殊召唤视为不同时处理。
			Duel.BreakEffect()
			-- 以融合召唤方式将所选融合怪兽表侧表示特殊召唤到自己场上。
			Duel.SpecialSummon(tc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)
		elseif ce~=nil then
			-- 走连锁素材分支时，让玩家从连锁素材组中选择融合素材。
			local mat2=Duel.SelectFusionMaterial(tp,tc,mg2,nil,chkf)
			local fop=ce:GetOperation()
			fop(ce,e,tp,tc,mat2)
		end
		tc:CompleteProcedure()
	end
end
-- ①特殊召唤衍生物分支的目标函数：检查自己怪兽区是否有空位，且能否特殊召唤与装备怪兽同种族·属性·攻击力的5星衍生物。
function s.tokentg(e,tp,eg,ep,ev,re,r,rp,chk)
	local tc=e:GetHandler():GetEquipTarget()
	-- 发动检查：确认自己怪兽区域至少有1个可用空格。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 发动检查：确认玩家能特殊召唤1只5星、守备力0且种族·属性·攻击力与装备怪兽相同的衍生物。
		and Duel.IsPlayerCanSpecialSummonMonster(tp,id+o,0,TYPES_TOKEN_MONSTER,tc:GetAttack(),0,5,tc:GetRace(),tc:GetAttribute()) end
	-- 向对方提示自己选择发动的是特殊召唤衍生物分支效果。
	Duel.Hint(HINT_OPSELECTED,1-tp,e:GetDescription())
	-- 登记操作信息：预计生成1只衍生物。
	Duel.SetOperationInfo(0,CATEGORY_TOKEN,nil,1,0,0)
	-- 登记操作信息：预计特殊召唤1只怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,0,0)
end
-- ①特殊召唤衍生物分支的处理函数：满足条件时创建「多普勒衍生物」，赋予其与装备怪兽相同的攻击力·种族·属性后特殊召唤到自己场上。
function s.tokenop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=c:GetEquipTarget()
	-- 处理时再次确认自己怪兽区域有可用空格。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 处理时再次确认能否特殊召唤对应参数的「多普勒衍生物」。
		and Duel.IsPlayerCanSpecialSummonMonster(tp,id+o,0,TYPES_TOKEN_MONSTER,tc:GetAttack(),0,5,tc:GetRace(),tc:GetAttribute()) then
		-- 创建1只「多普勒衍生物」卡片实例。
		local token=Duel.CreateToken(tp,id+o)
		-- 把持有和装备怪兽相同种族·属性·攻击力的（先注册攻击力设置效果，随后克隆修改为种族·属性变更效果）。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_SET_ATTACK)
		e1:SetValue(tc:GetAttack())
		e1:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TOFIELD)
		token:RegisterEffect(e1)
		local e2=e1:Clone()
		e2:SetCode(EFFECT_CHANGE_RACE)
		e2:SetValue(tc:GetRace())
		token:RegisterEffect(e2)
		local e3=e1:Clone()
		e3:SetCode(EFFECT_CHANGE_ATTRIBUTE)
		e3:SetValue(tc:GetAttribute())
		token:RegisterEffect(e3)
		-- 将设定好攻击力·种族·属性的衍生物特殊召唤到自己场上（表侧表示）。
		Duel.SpecialSummon(token,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- ②的发动条件函数：获取装备怪兽及其战斗对象并暂存至 LabelObject，判断是否满足攻击宣言时发动条件。
function s.atkcon(e,tp,eg,ep,ev,re,r,rp)
	local ec=e:GetHandler():GetEquipTarget()
	local tc=ec:GetBattleTarget()
	e:SetLabelObject(tc)
	-- 【确认真实脚本缺陷 / YGO398】本卡装备限制未限定为己方怪兽（可装备给对方怪兽），且此处仅检查了 not ec:IsAttack(0) and tc and tc:IsFaceup()，缺少对战斗对象控制者的校验（如 tc:IsControler(1-tp)）；而 s.atkop 中却有 tc:IsControler(1-tp) 判定。影响：装备给对方怪兽或控制权转移后，该怪兽与己方怪兽战斗时仍会误允许发动②，但处理时因控制者不符而空发。正确思路：在 s.atkcon 中补充 tc:IsControler(1-tp) 校验。
	return not ec:IsAttack(0) and tc and tc:IsFaceup()
end
-- ②的目标函数：允许发动，并将暂存的战斗对象怪兽与当前效果建立联系。
function s.atktg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	e:GetLabelObject():CreateEffectRelation(e)
end
-- ②的效果处理函数：若装备怪兽攻击力大于0、战斗对象仍与效果有联系且为对方场上的表侧怪兽并可受影响，则令其攻击力下降装备怪兽的攻击力数值。
function s.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local ec=c:GetEquipTarget()
	local tc=e:GetLabelObject()
	if ec:GetAttack() > 0 and tc:IsRelateToEffect(e) and tc:IsFaceup() and tc:IsControler(1-tp) and not tc:IsImmuneToEffect(e) then
		-- 那只对方怪兽的攻击力下降装备怪兽的攻击力数值。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue((ec:GetAttack())*-1)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
	end
end
