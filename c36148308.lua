--命の奇跡
-- 效果：
-- 地属性同调怪兽才能装备。
-- ①：只在装备怪兽和对方怪兽进行战斗的伤害计算时，那只对方怪兽的攻击力下降1500。
-- ②：1回合1次，怪兽的表示形式变更的场合，以场上1张卡为对象才能发动。那张卡破坏。
-- ③：这张卡从魔法与陷阱区域送去墓地的场合，把自己场上1只「动力工具」同调怪兽解放才能发动。从额外卡组把1只「生命激流龙」当作同调召唤作特殊召唤。
local s,id=GetID()
-- 初始化「生命的奇迹」的装备发动、装备对象限制及①②③效果
function s.initial_effect(c)
	-- 地属性同调怪兽才能装备。（发动时以1只地属性同调怪兽为对象并装备此卡）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_CONTINUOUS_TARGET)
	e1:SetTarget(s.target)
	e1:SetOperation(s.operation)
	c:RegisterEffect(e1)
	-- 地属性同调怪兽才能装备。（设置不会被无效的装备对象限制）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_EQUIP_LIMIT)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e2:SetValue(s.eqlimit)
	c:RegisterEffect(e2)
	-- ①：只在装备怪兽和对方怪兽进行战斗的伤害计算时，那只对方怪兽的攻击力下降1500。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetCode(EFFECT_UPDATE_ATTACK)
	e3:SetRange(LOCATION_SZONE)
	e3:SetTargetRange(0,LOCATION_MZONE)
	e3:SetCondition(s.atkcon)
	e3:SetTarget(s.atktg)
	e3:SetValue(-1500)
	c:RegisterEffect(e3)
	-- ②：1回合1次，怪兽的表示形式变更的场合，以场上1张卡为对象才能发动。那张卡破坏。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,0))  --"场上1张卡破坏"
	e4:SetCategory(CATEGORY_DESTROY)
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e4:SetCode(EVENT_CHANGE_POS)
	e4:SetRange(LOCATION_SZONE)
	e4:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
	e4:SetCountLimit(1)
	e4:SetTarget(s.destg)
	e4:SetOperation(s.desop)
	c:RegisterEffect(e4)
	-- ③：这张卡从魔法与陷阱区域送去墓地的场合，把自己场上1只「动力工具」同调怪兽解放才能发动。从额外卡组把1只「生命激流龙」当作同调召唤作特殊召唤。
	local e5=Effect.CreateEffect(c)
	e5:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e5:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e5:SetCode(EVENT_TO_GRAVE)
	e5:SetProperty(EFFECT_FLAG_DELAY)
	e5:SetLabel(0)
	e5:SetCondition(s.spcon)
	e5:SetCost(s.spcost)
	e5:SetTarget(s.sptg)
	e5:SetOperation(s.spop)
	c:RegisterEffect(e5)
end
-- 过滤条件：表侧表示的地属性同调怪兽
function s.filter(c)
	return c:IsFaceup() and c:IsAttribute(ATTRIBUTE_EARTH) and c:IsType(TYPE_SYNCHRO)
end
-- 装备发动时的target函数：检查并选择场上1只地属性同调怪兽作为装备对象
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and s.filter(chkc) end
	-- 发动检测：场上是否存在至少1只表侧表示的地属性同调怪兽可作为装备对象
	if chk==0 then return Duel.IsExistingTarget(s.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	-- 向自己玩家发送提示：请选择要装备的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让玩家从双方怪兽区域选择1只表侧表示的地属性同调怪兽作为效果对象
	Duel.SelectTarget(tp,s.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
	-- 登记操作信息：此效果将装备本卡自身
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,e:GetHandler(),1,0,0)
end
-- 装备发动时的operation函数：若本卡与对象均有效且对象为表侧表示，则将本卡装备给对象
function s.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的装备对象怪兽
	local tc=Duel.GetFirstTarget()
	if e:GetHandler():IsRelateToEffect(e) and tc:IsRelateToEffect(e) and tc:IsFaceup() then
		-- 将本卡装备给目标怪兽
		Duel.Equip(tp,e:GetHandler(),tc)
	end
end
-- 装备对象限制：只允许装备给地属性同调怪兽
function s.eqlimit(e,c)
	return c:IsAttribute(ATTRIBUTE_EARTH) and c:IsType(TYPE_SYNCHRO)
end
-- ①效果的适用条件：当前处于伤害计算时，且装备怪兽存在并与对方怪兽处于战斗关系中
function s.atkcon(e)
	local ec=e:GetHandler():GetEquipTarget()
	-- 检查当前阶段为伤害计算时（PHASE_DAMAGE_CAL），且装备怪兽有战斗对象并仍与该战斗相关
	return Duel.GetCurrentPhase()==PHASE_DAMAGE_CAL and ec and ec:GetBattleTarget() and ec:IsRelateToBattle()
end
-- ①效果的目标过滤：只影响与装备怪兽进行战斗的那只对方怪兽
function s.atktg(e,c)
	local ec=e:GetHandler():GetEquipTarget()
	return c==ec:GetBattleTarget()
end
-- ②效果的target函数：检查并选择场上1张卡作为破坏对象
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsOnField() end
	-- 发动检测：双方场上是否存在至少1张可作为对象的卡
	if chk==0 then return Duel.IsExistingTarget(nil,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil) end
	-- 向自己玩家发送提示：请选择要破坏的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让玩家从双方场上选择1张卡作为破坏对象
	local g=Duel.SelectTarget(tp,nil,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,nil)
	-- 登记操作信息：将所选的1张卡破坏
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
end
-- ②效果的operation函数：若对象卡仍与效果相关，则将其破坏
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的破坏对象卡
	local tc=Duel.GetFirstTarget()
	-- 若目标卡仍与本效果有联系，则以效果原因将其破坏
	if tc:IsRelateToEffect(e) then Duel.Destroy(tc,REASON_EFFECT) end
end
-- ③效果的发动条件：此卡先前位于魔法与陷阱区域且格子序号小于5（即非场地区）
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsPreviousLocation(LOCATION_SZONE) and c:GetPreviousSequence()<5
end
-- ③效果的解放过滤条件：己方场上「动力工具」同调怪兽，且假设其离场后额外卡组存在可当作同调召唤特殊召唤的「生命激流龙」
function s.cfilter(c,e,tp)
	return c:IsSetCard(0xc2) and c:IsType(TYPE_SYNCHRO)
		-- 检查假设该「动力工具」同调怪兽离场后，额外卡组是否存在满足条件的「生命激流龙」
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,c)
end
-- ③效果的特召过滤条件：额外卡组的「生命激流龙」可当作同调召唤特殊召唤，且有可用的额外怪兽出厂空格
function s.spfilter(c,e,tp,sc)
	return c:IsCode(25165047) and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_SYNCHRO,tp,false,false)
		-- 检查假设指定怪兽离场后，己方场上是否有可供「生命激流龙」从额外卡组特殊召唤的空格
		and Duel.GetLocationCountFromEx(tp,tp,sc,c)>0
end
-- ③效果的cost函数：检查并解放己方场上1只满足条件的「动力工具」同调怪兽
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检测：己方场上是否存在至少1只满足条件的「动力工具」同调怪兽可供解放
	if chk==0 then return Duel.CheckReleaseGroup(tp,s.cfilter,1,nil,e,tp) end
	-- 向自己玩家发送提示：请选择要解放的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)  --"请选择要解放的卡"
	-- 让玩家选择1只己方场上的「动力工具」同调怪兽用于解放
	local g=Duel.SelectReleaseGroup(tp,s.cfilter,1,1,nil,e,tp)
	-- 以支付代价原因解放所选的「动力工具」同调怪兽
	Duel.Release(g,REASON_COST)
end
-- ③效果的target函数：检查强制同调素材限制，并在未经过cost校验时确认额外卡组有可特召的「生命激流龙」
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查玩家是否受到必须使用特定怪兽作为同调素材的限制（无素材时无法满足）
	if chk==0 then return aux.MustMaterialCheck(nil,tp,EFFECT_MUST_BE_SMATERIAL)
		-- 若已通过cost函数校验则跳过重复检查，否则确认额外卡组仍有可特召的「生命激流龙」
		and (e:IsCostChecked() or Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,nil)) end
	-- 登记操作信息：从自己额外卡组特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- ③效果的operation函数：重新检查素材限制后从额外卡组选择1只「生命激流龙」当作同调召唤特殊召唤
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 处理时再次检查强制同调素材限制，若不满足则终止处理
	if not aux.MustMaterialCheck(nil,tp,EFFECT_MUST_BE_SMATERIAL) then return end
	-- 向自己玩家发送提示：请选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从额外卡组选择1只满足条件的「生命激流龙」
	local tc=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp,nil):GetFirst()
	-- [真缺陷/YGO395] 将选中的「生命激流龙」当作同调召唤特殊召唤，但缺少 tc:SetMaterial(nil)：若该怪兽曾被正规召唤过并回到额外卡组，其 GetMaterial() 会残留旧素材信息（正确做法应在 Duel.SpecialSummon 前调用 tc:SetMaterial(nil)）
	if tc and Duel.SpecialSummon(tc,SUMMON_TYPE_SYNCHRO,tp,tp,false,false,POS_FACEUP)>0 then
		tc:CompleteProcedure()
	end
end
