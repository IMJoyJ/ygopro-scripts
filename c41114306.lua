--方界獣ダーク・ガネックス
-- 效果：
-- 这张卡不能通常召唤。把自己场上1只「方界」怪兽送去墓地的场合可以特殊召唤。
-- ①：这个方法特殊召唤的这张卡的攻击力上升1000。
-- ②：这张卡战斗破坏怪兽时，以自己墓地最多2只「方界胤 毗贾姆」为对象才能发动。这张卡送去墓地，作为对象的怪兽特殊召唤。那之后，可以从卡组把1只「方界兽 利刃之迦楼迪亚」加入手卡。
function c41114306.initial_effect(c)
	c:EnableReviveLimit()
	-- 这张卡不能通常召唤。把自己场上1只表侧表示的「方界」怪兽送去墓地的场合可以特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_SPSUMMON_PROC)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e2:SetRange(LOCATION_HAND)
	e2:SetCondition(c41114306.spcon)
	e2:SetTarget(c41114306.sptg)
	e2:SetOperation(c41114306.spop)
	c:RegisterEffect(e2)
	-- ②：这张卡战斗破坏怪兽时，以自己墓地最多2只「方界胤 毗贾姆」为对象才能发动。这张卡送去墓地，作为对象的怪兽特殊召唤。那之后，可以从卡组把1只「方界兽 利刃之迦楼迪亚」加入手卡。；【脚本缺陷 YGO402】e3的SetCategory漏掉了 CATEGORY_TOGRAVE。
	local e3=Effect.CreateEffect(c)
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOHAND+CATEGORY_SEARCH)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_BATTLE_DESTROYING)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	-- 设置发动条件为aux.bdcon：确认自身与本次战斗相关（通常用于EVENT_BATTLE_DESTROYING）。
	e3:SetCondition(aux.bdcon)
	e3:SetTarget(c41114306.sptg2)
	e3:SetOperation(c41114306.spop2)
	c:RegisterEffect(e3)
end
-- 特殊召唤手续过滤函数：筛选出自己场上表侧表示、可作为代价送去墓地的「方界」怪兽，且该卡离开后自己怪兽区至少有1个空位。
function c41114306.filter(c,tp)
	-- 检查怪兽是否为表侧表示、「方界」字段（0xe3）、可作为代价送去墓地，且其离场后自己怪兽区仍有空位（Duel.GetMZoneCount(tp,c)>0）。
	return c:IsFaceup() and c:IsSetCard(0xe3) and c:IsAbleToGraveAsCost() and Duel.GetMZoneCount(tp,c)>0
end
-- 特殊召唤手续条件函数：检查自己场上是否存在满足filter的「方界」怪兽。
function c41114306.spcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	-- 检查自己怪兽区域是否存在至少1只满足filter的卡。
	return Duel.IsExistingMatchingCard(c41114306.filter,tp,LOCATION_MZONE,0,1,nil,tp)
end
-- 特殊召唤手续目标选择函数：让玩家选择1只满足filter的「方界」怪兽，并存入LabelObject供spop送墓。
function c41114306.sptg(e,tp,eg,ep,ev,re,r,rp,chk,c)
	-- 获取自己怪兽区域满足filter的所有「方界」怪兽。
	local g=Duel.GetMatchingGroup(c41114306.filter,tp,LOCATION_MZONE,0,nil,tp)
	-- 向自己（tp）发送选择提示：“请选择要送去墓地的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	local tc=g:SelectUnselect(nil,tp,false,true,1,1)
	if tc then
		e:SetLabelObject(tc)
		return true
	else return false end
end
-- 特殊召唤手续处理函数：将所选「方界」怪兽送去墓地，并为这张卡附加攻击力上升1000的自身效果。
function c41114306.spop(e,tp,eg,ep,ev,re,r,rp,c)
	local g=e:GetLabelObject()
	-- 以特殊召唤手续原因（REASON_SPSUMMON）将LabelObject中的「方界」怪兽送去墓地。
	Duel.SendtoGrave(g,REASON_SPSUMMON)
	-- ①：这个方法特殊召唤的这张卡的攻击力上升1000。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetValue(1000)
	e1:SetReset(RESET_EVENT+0xff0000)
	c:RegisterEffect(e1)
end
-- 苏生过滤函数：筛选出卡号15610297（「方界胤 毗贾姆」）且可被本效果特殊召唤的怪兽。
function c41114306.spfilter(c,e,tp)
	return c:IsCode(15610297) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ②效果对象合法性及发动检查函数：供对象转移（chkc）与发动前确认（chk==0）使用。
function c41114306.sptg2(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c41114306.spfilter(chkc,e,tp) end
	-- 检查这张卡离开怪兽区后，自己怪兽区是否至少有1个可用空位。
	if chk==0 then return Duel.GetMZoneCount(tp,e:GetHandler(),tp)>0
		-- 检查自己墓地是否存在至少1只可成为对象的「方界胤 毗贾姆」。
		and Duel.IsExistingTarget(c41114306.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	local ft=2
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if Duel.IsPlayerAffectedByEffect(tp,59822133) then ft=1 end
	-- 将最多可选择的对象数ft限制为不超过自身离场后的可用怪兽区空位数。
	ft=math.min(ft,(Duel.GetMZoneCount(tp,e:GetHandler(),tp)))
	-- 向自己（tp）发送选择提示：“请选择要特殊召唤的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己墓地选择1至ft只「方界胤 毗贾姆」作为本效果的对象。
	local g=Duel.SelectTarget(tp,c41114306.spfilter,tp,LOCATION_GRAVE,0,1,ft,nil,e,tp)
	-- 设置操作信息：本次连锁将特殊召唤所选的「方界胤 毗贾姆」g（未设置CATEGORY_TOGRAVE的OperationInfo）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,g:GetCount(),0,0)
end
-- 检索过滤函数：筛选出卡号78509901（「方界兽 利刃之迦楼迪亚」）且可加入手卡的卡。
function c41114306.thfilter(c)
	return c:IsCode(78509901) and c:IsAbleToHand()
end
-- ②效果处理函数：将自身送去墓地，特殊召唤作为对象的「方界胤 毗贾姆」，之后可选从卡组检索1只「方界兽 利刃之迦楼迪亚」加入手卡。
function c41114306.spop2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 【脚本缺陷 YGO402】若自身仍与本效果关联，则以效果原因（REASON_EFFECT）将自身送去墓地，送墓失败则终止处理；但e3的SetCategory仅包含 CATEGORY_SPECIAL_SUMMON+CATEGORY_TOHAND+CATEGORY_SEARCH，漏掉了 CATEGORY_TOGRAVE（且sptg2中也未设置对应的CATEGORY_TOGRAVE OperationInfo）。影响：依赖Effect.GetCategory/IsHasCategory检测送墓效果的判定会漏识别e3。正确做法是在e3:SetCategory中补上 CATEGORY_TOGRAVE，并在sptg2中补充 Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,e:GetHandler(),1,0,0)。
	if not c:IsRelateToEffect(e) or Duel.SendtoGrave(c,REASON_EFFECT)==0 then return end
	-- 重新获取自己怪兽区当前可用的空格数。
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	if ft<=0 then return end
	-- 从连锁目标中筛选出仍与本效果关联的「方界胤 毗贾姆」。
	local sg=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(Card.IsRelateToEffect,nil,e)
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if sg:GetCount()>1 and Duel.IsPlayerAffectedByEffect(tp,59822133) then return end
	if sg:GetCount()>ft then
		-- 向自己（tp）发送选择提示：“请选择要特殊召唤的卡”。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		sg=sg:Select(tp,ft,ft,nil)
	end
	-- 将选定的「方界胤 毗贾姆」以表侧表示特殊召唤到自己场上，若至少成功1只则继续询问是否检索。
	if Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)~=0 then
		-- 获取自己卡组中所有可加入手卡的「方界兽 利刃之迦楼迪亚」。
		local g=Duel.GetMatchingGroup(c41114306.thfilter,tp,LOCATION_DECK,0,nil)
		-- 若卡组存在可检索的目标，询问玩家是否要将1只「方界兽 利刃之迦楼迪亚」加入手卡。
		if g:GetCount()>0 and Duel.SelectYesNo(tp,aux.Stringid(41114306,0)) then  --"是否把1只「方界兽 利刃之迦楼迪亚」加入手卡？"
			-- 中断当前效果处理（Duel.BreakEffect），使之后的检索视为“那之后”的不同时处理（会造成错时点）。
			Duel.BreakEffect()
			-- 向自己（tp）发送选择提示：“请选择要加入手牌的卡”。
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
			g=g:Select(tp,1,1,nil)
			-- 以效果原因（REASON_EFFECT）将所选的「方界兽 利刃之迦楼迪亚」加入自己手卡。
			Duel.SendtoHand(g,tp,REASON_EFFECT)
			-- 向对方（1-tp）展示加入手卡的卡片以作确认。
			Duel.ConfirmCards(1-tp,g)
		end
	end
end
