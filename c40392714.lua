--方界帝ゲイラ・ガイル
-- 效果：
-- 这张卡不能通常召唤。把自己场上1只「方界」怪兽送去墓地的场合可以特殊召唤。
-- ①：这个方法特殊召唤的这张卡的攻击力上升800。
-- ②：这张卡从手卡的特殊召唤成功的场合发动。给与对方800伤害。
-- ③：这张卡战斗的伤害步骤结束时，以自己墓地最多2只「方界胤 毗贾姆」为对象才能发动。这张卡送去墓地，作为对象的怪兽特殊召唤。那之后，可以从卡组把1只「方界帝 神火之德拉耆尼」加入手卡。
function c40392714.initial_effect(c)
	c:EnableReviveLimit()
	-- 这张卡不能通常召唤。把自己场上1只表侧表示的「方界」怪兽送去墓地的场合可以特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_SPSUMMON_PROC)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e2:SetRange(LOCATION_HAND)
	e2:SetCondition(c40392714.spcon)
	e2:SetOperation(c40392714.spop)
	c:RegisterEffect(e2)
	-- ②：这张卡从手卡特殊召唤的场合发动。给与对方800伤害。
	local e3=Effect.CreateEffect(c)
	e3:SetCategory(CATEGORY_DAMAGE)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e3:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	e3:SetCondition(c40392714.damcon)
	e3:SetTarget(c40392714.damtg)
	e3:SetOperation(c40392714.damop)
	c:RegisterEffect(e3)
	-- ③：这张卡进行战斗的伤害步骤结束时，以自己墓地最多2只「方界胤 毗贾姆」为对象才能发动。这张卡送去墓地，作为对象的怪兽特殊召唤。那之后，可以从卡组把1只「方界帝 神火之德拉耆尼」加入手卡。（注意：e4 的 SetCategory 漏写了 CATEGORY_TOGRAVE，存在真实缺陷 YGO402）
	local e4=Effect.CreateEffect(c)
	e4:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOHAND+CATEGORY_SEARCH)
	e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e4:SetCode(EVENT_DAMAGE_STEP_END)
	e4:SetProperty(EFFECT_FLAG_CARD_TARGET)
	-- 使用通用辅助函数 aux.dsercon 判定伤害步骤结束时的触发条件（自身仍在战斗中或已战斗破坏）。
	e4:SetCondition(aux.dsercon)
	e4:SetTarget(c40392714.sptg2)
	e4:SetOperation(c40392714.spop2)
	c:RegisterEffect(e4)
end
-- 定义特殊召唤手续的代价筛选条件：自己场上表侧表示的「方界」怪兽、可作为代价送去墓地，且满足腾出怪兽区格子条件。
function c40392714.filter(c,ft)
	return c:IsFaceup() and c:IsSetCard(0xe3) and c:IsAbleToGraveAsCost() and (ft>0 or c:GetSequence()<5)
end
-- 特殊召唤手续的发动条件检查：确认当前格子条件与场上是否存在满足条件的「方界」怪兽。
function c40392714.spcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	-- 获取自己怪兽区的可用空格数。
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	-- 判断空格数大于 -1 且场上至少存在1只符合条件的「方界」怪兽（保证送墓后有位置特召）。
	return ft>-1 and Duel.IsExistingMatchingCard(c40392714.filter,tp,LOCATION_MZONE,0,1,nil,ft)
end
-- 特殊召唤手续的处理：将场上1只满足条件的「方界」怪兽作为代价送去墓地，并为自身赋予攻击力上升800的效果。
function c40392714.spop(e,tp,eg,ep,ev,re,r,rp,c)
	-- 重新获取自己怪兽区的可用空格数。
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	-- 向自己玩家发送选择要送去墓地的卡的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让玩家从自己怪兽区选择1只满足条件的「方界」怪兽。
	local g=Duel.SelectMatchingCard(tp,c40392714.filter,tp,LOCATION_MZONE,0,1,1,nil,ft)
	-- 以代价原因将选中的「方界」怪兽送去墓地。
	Duel.SendtoGrave(g,REASON_COST)
	-- ①：这个方法特殊召唤的这张卡的攻击力上升800。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetValue(800)
	e1:SetReset(RESET_EVENT+0xff0000)
	c:RegisterEffect(e1)
end
-- ②效果的发动条件：判定自身在特殊召唤前的位置是否为手卡。
function c40392714.damcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsPreviousLocation(LOCATION_HAND)
end
-- ②效果的目标设置：将对方设为对象玩家、800设为参数，并登记伤害操作信息。
function c40392714.damtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置伤害效果的对象玩家为对方（1-tp）。
	Duel.SetTargetPlayer(1-tp)
	-- 设置伤害效果的对象参数（伤害值）为800。
	Duel.SetTargetParam(800)
	-- 登记效果伤害的操作信息，目标玩家为对方，伤害值为800。
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,800)
end
-- ②效果的处理：读取对象玩家与伤害值，给予对方800点效果伤害。
function c40392714.damop(e,tp,eg,ep,ev,re,r,rp)
	-- 从连锁信息中取出对象玩家 p 与伤害值 d。
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 以效果原因给予对方800点伤害。
	Duel.Damage(p,d,REASON_EFFECT)
end
-- 定义③效果的墓地苏生对象筛选条件：卡号为「方界胤 毗贾姆」（15610297）且可被特殊召唤。
function c40392714.spfilter(c,e,tp)
	return c:IsCode(15610297) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ③效果的发动检查与目标选择前置：确认自身送墓后有空位、自身与战斗相关联且墓地存在可特召的「方界胤 毗贾姆」。
function c40392714.sptg2(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c40392714.spfilter(chkc,e,tp) end
	-- 发动前确认将自身移开后自己怪兽区至少有1个空位，且自身确实进行了这次战斗。
	if chk==0 then return Duel.GetMZoneCount(tp,e:GetHandler(),tp)>0 and c:IsRelateToBattle()
		-- 发动前确认自己墓地至少存在1只可被特殊召唤的「方界胤 毗贾姆」。
		and Duel.IsExistingTarget(c40392714.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	local ft=2
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if Duel.IsPlayerAffectedByEffect(tp,59822133) then ft=1 end
	-- 将可选数量上限收窄为「青眼精灵龙」限制数（ft）与自身离开后可用怪兽区数量的较小值。
	ft=math.min(ft,(Duel.GetMZoneCount(tp,e:GetHandler(),tp)))
	-- 向自己玩家发送选择要特殊召唤的卡的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从自己墓地选择1至 ft 只「方界胤 毗贾姆」作为取对象目标。
	local g=Duel.SelectTarget(tp,c40392714.spfilter,tp,LOCATION_GRAVE,0,1,ft,nil,e,tp)
	-- 登记特殊召唤的操作信息，目标为选中的「方界胤 毗贾姆」卡片组。（补充提示：此处亦未为自身送墓登记 CATEGORY_TOGRAVE 的 OperationInfo）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,g:GetCount(),0,0)
end
-- 定义③效果后续检索的筛选条件：卡号为「方界帝 神火之德拉耆尼」（77387463）且可加入手卡。
function c40392714.thfilter(c)
	return c:IsCode(77387463) and c:IsAbleToHand()
end
-- ③效果的处理：将自身送去墓地，特殊召唤作为对象的「方界胤 毗贾姆」，之后可选从卡组检索1只「方界帝 神火之德拉耆尼」。（缺陷提示：YGO402，e4 的 SetCategory 漏写 CATEGORY_TOGRAVE）
function c40392714.spop2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 【真实缺陷 / YGO402】效果结算时以 REASON_EFFECT 将自身送去墓地，但 e4:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOHAND+CATEGORY_SEARCH) 未包含 CATEGORY_TOGRAVE（且 sptg2 未登记对应 SetOperationInfo）。正确做法是在 e4:SetCategory 中补充 +CATEGORY_TOGRAVE（并可按需在 sptg2 补充 SetOperationInfo(0,CATEGORY_TOGRAVE,c,1,0,0)）。
	if not c:IsRelateToEffect(e) or Duel.SendtoGrave(c,REASON_EFFECT)==0 then return end
	-- 自身送去墓地后获取自己怪兽区当前可用空格数。
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	if ft<=0 then return end
	-- 从连锁对象中过滤出仍与本效果保持关联的「方界胤 毗贾姆」。
	local sg=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(Card.IsRelateToEffect,nil,e)
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if sg:GetCount()>1 and Duel.IsPlayerAffectedByEffect(tp,59822133) then return end
	if sg:GetCount()>ft then
		-- 若有效对象数超过当前可用空格数，提示玩家选择要特殊召唤的卡。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		sg=sg:Select(tp,ft,ft,nil)
	end
	-- 尝试以表侧表示特殊召唤选中的「方界胤 毗贾姆」，若至少成功特召1只则进入后续检索处理。
	if Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)~=0 then
		-- 从自己卡组获取所有满足条件的「方界帝 神火之德拉耆尼」。
		local g=Duel.GetMatchingGroup(c40392714.thfilter,tp,LOCATION_DECK,0,nil)
		-- 若卡组存在可检索的「方界帝 神火之德拉耆尼」，询问玩家是否将其加入手卡。
		if g:GetCount()>0 and Duel.SelectYesNo(tp,aux.Stringid(40392714,0)) then  --"是否把1只「方界帝 神火之德拉耆尼」加入手卡？"
			-- 中断效果处理，使后续检索与前面的特殊召唤视为不同时处理。
			Duel.BreakEffect()
			-- 向自己玩家发送选择要加入手卡的卡的提示信息。
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
			g=g:Select(tp,1,1,nil)
			-- 以效果原因将选中的「方界帝 神火之德拉耆尼」加入自己手卡。
			Duel.SendtoHand(g,tp,REASON_EFFECT)
			-- 向对方展示加入手卡的「方界帝 神火之德拉耆尼」。
			Duel.ConfirmCards(1-tp,g)
		end
	end
end
