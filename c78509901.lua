--方界獣ブレード・ガルーディア
-- 效果：
-- 这张卡不能通常召唤。把自己场上2只「方界」怪兽送去墓地的场合可以特殊召唤。
-- ①：这个方法特殊召唤的这张卡的攻击力上升2000。
-- ②：这张卡在同1次的战斗阶段中可以作2次攻击。
-- ③：这张卡战斗破坏怪兽时，以自己墓地最多3只「方界胤 毗贾姆」为对象才能发动。这张卡送去墓地，作为对象的怪兽特殊召唤。那之后，可以从卡组把1只「方界超兽 破坏之乾闼尔」加入手卡。
function c78509901.initial_effect(c)
	c:EnableReviveLimit()
	-- 这张卡不能通常召唤。把自己场上2只表侧表示的「方界」怪兽送去墓地的场合可以特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_SPSUMMON_PROC)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e2:SetRange(LOCATION_HAND)
	e2:SetCondition(c78509901.spcon)
	e2:SetTarget(c78509901.sptg)
	e2:SetOperation(c78509901.spop)
	c:RegisterEffect(e2)
	-- ②：这张卡在同1次的战斗阶段中可以作2次攻击。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetCode(EFFECT_EXTRA_ATTACK)
	e3:SetValue(1)
	c:RegisterEffect(e3)
	-- ③：这张卡战斗破坏怪兽时，以自己墓地最多3只「方界胤 毗贾姆」为对象才能发动。这张卡送去墓地，作为对象的怪兽特殊召唤。那之后，可以从卡组把1只「方界超兽 破坏之乾闼尔」加入手卡。（【缺陷/YGO402】SetCategory 漏写 CATEGORY_TOGRAVE，sptg2 也漏写对应的 SetOperationInfo。）
	local e4=Effect.CreateEffect(c)
	e4:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOHAND+CATEGORY_SEARCH)
	e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e4:SetCode(EVENT_BATTLE_DESTROYING)
	e4:SetProperty(EFFECT_FLAG_CARD_TARGET)
	-- 设置战斗破坏怪兽时的发动条件：这张卡与本次战斗相关（aux.bdcon）。
	e4:SetCondition(aux.bdcon)
	e4:SetTarget(c78509901.sptg2)
	e4:SetOperation(c78509901.spop2)
	c:RegisterEffect(e4)
end
-- 过滤自己怪兽区表侧表示、属于「方界」字段（0xe3）且可以作为代价送去墓地的怪兽。
function c78509901.filter(c)
	return c:IsFaceup() and c:IsSetCard(0xe3) and c:IsAbleToGraveAsCost()
end
-- 特殊召唤手续的出场条件：检查自己场上是否有2只符合条件且送墓后能腾出怪兽区空位的「方界」怪兽。
function c78509901.spcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	-- 获取自己怪兽区所有满足条件的表侧表示「方界」怪兽组。
	local mg=Duel.GetMatchingGroup(c78509901.filter,tp,LOCATION_MZONE,0,nil)
	-- 检查该卡片组中是否存在2只送墓后自己怪兽区仍有空位的组合（aux.mzctcheck）。
	return mg:CheckSubGroup(aux.mzctcheck,2,2,tp)
end
-- 特殊召唤手续的选择代价阶段：提示并让玩家选择2只符合条件的「方界」怪兽作为送墓素材并绑定至 LabelObject。
function c78509901.sptg(e,tp,eg,ep,ev,re,r,rp,chk,c)
	-- 获取自己怪兽区所有满足条件的表侧表示「方界」怪兽组。
	local mg=Duel.GetMatchingGroup(c78509901.filter,tp,LOCATION_MZONE,0,nil)
	-- 提示玩家选择要送去墓地的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让玩家从可选怪兽中选择2只送墓后仍有怪兽区空位的组合（可取消）。
	local sg=mg:SelectSubGroup(tp,aux.mzctcheck,true,2,2,tp)
	if sg then
		sg:KeepAlive()
		e:SetLabelObject(sg)
		return true
	else return false end
end
-- 特殊召唤手续的处理：将所选2只怪兽作为特召素材送去墓地，并为这张卡赋予攻击力上升2000的单卡永续效果。
function c78509901.spop(e,tp,eg,ep,ev,re,r,rp,c)
	local g=e:GetLabelObject()
	-- 以特殊召唤手续原因（REASON_SPSUMMON）将所选2只「方界」怪兽送去墓地。
	Duel.SendtoGrave(g,REASON_SPSUMMON)
	g:DeleteGroup()
	-- ①：这个方法特殊召唤的这张卡的攻击力上升2000。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetValue(2000)
	e1:SetReset(RESET_EVENT+0xff0000)
	c:RegisterEffect(e1)
end
-- 过滤自己墓地中卡号为 15610297（「方界胤 毗贾姆」）且可以被特殊召唤的怪兽。
function c78509901.spfilter(c,e,tp)
	return c:IsCode(15610297) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ③效果的发动校验与取对象：检查自身离场后怪兽区空位、考虑青眼精灵龙限制后，选取最多3只墓地「方界胤 毗贾姆」作为对象。
function c78509901.sptg2(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c78509901.spfilter(chkc,e,tp) end
	-- 校验将自身送墓离场后自己怪兽区是否有可用空位。
	if chk==0 then return Duel.GetMZoneCount(tp,e:GetHandler(),tp)>0
		-- 校验自己墓地是否存在至少1只可被选为对象并特殊召唤的「方界胤 毗贾姆」。
		and Duel.IsExistingTarget(c78509901.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	local ft=3
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if Duel.IsPlayerAffectedByEffect(tp,59822133) then ft=1 end
	-- 将最大可选数量限制为3与自身离场后可用怪兽区空位数中的较小值。
	ft=math.min(ft,(Duel.GetMZoneCount(tp,e:GetHandler(),tp)))
	-- 提示玩家选择要特殊召唤的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从自己墓地选择1至 ft 只「方界胤 毗贾姆」作为对象。
	local g=Duel.SelectTarget(tp,c78509901.spfilter,tp,LOCATION_GRAVE,0,1,ft,nil,e,tp)
	-- 设置连锁操作信息：特殊召唤所选数量的「方界胤 毗贾姆」（CATEGORY_SPECIAL_SUMMON）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,g:GetCount(),0,0)
end
-- 过滤自己卡组中卡号为 4998619（「方界超兽 破坏之乾闼尔」）且可以加入手卡的卡。
function c78509901.thfilter(c)
	return c:IsCode(4998619) and c:IsAbleToHand()
end
-- ③效果的处理：将自身送去墓地后特殊召唤对象「方界胤 毗贾姆」，那之后可从卡组检索1只「方界超兽 破坏之乾闼尔」加入手卡。
function c78509901.spop2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 【缺陷/YGO402】此处以效果原因调用 Duel.SendtoGrave(c,REASON_EFFECT) 将自身送去墓地（非代价），但效果 e4 的 SetCategory 漏写了 CATEGORY_TOGRAVE，导致依赖分类检测的效果（如针对送墓效果发动的对应卡）可能无法正确识别。应补上 CATEGORY_TOGRAVE 及对应的 SetOperationInfo。
	if not c:IsRelateToEffect(e) or Duel.SendtoGrave(c,REASON_EFFECT)==0 then return end
	-- 获取自身送墓离场后自己怪兽区的当前可用空位数。
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	if ft<=0 then return end
	-- 获取本次连锁中仍与本效果关联的对象卡片组。
	local sg=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(Card.IsRelateToEffect,nil,e)
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if sg:GetCount()>1 and Duel.IsPlayerAffectedByEffect(tp,59822133) then return end
	if sg:GetCount()>ft then
		-- 提示玩家选择要特殊召唤的卡。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		sg=sg:Select(tp,ft,ft,nil)
	end
	-- 以表侧表示特殊召唤对象「方界胤 毗贾姆」，若至少成功特殊召唤1只则继续执行检索步骤。
	if Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)~=0 then
		-- 获取自己卡组中所有可加入手卡的「方界超兽 破坏之乾闼尔」。
		local g=Duel.GetMatchingGroup(c78509901.thfilter,tp,LOCATION_DECK,0,nil)
		-- 若卡组存在可检索卡，则询问玩家是否把1只「方界超兽 破坏之乾闼尔」加入手卡。
		if g:GetCount()>0 and Duel.SelectYesNo(tp,aux.Stringid(78509901,0)) then  --"是否把1只「方界超兽 破坏之乾闼尔」加入手卡？"
			-- 中断效果处理，使检索「方界超兽 破坏之乾闼尔」与前面的特殊召唤视为不同时处理（Duel.BreakEffect）。
			Duel.BreakEffect()
			-- 提示玩家选择要加入手卡的卡。
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
			g=g:Select(tp,1,1,nil)
			-- 以效果原因将选出的「方界超兽 破坏之乾闼尔」加入自己手卡。
			Duel.SendtoHand(g,tp,REASON_EFFECT)
			-- 向对方玩家展示确认加入手卡的「方界超兽 破坏之乾闼尔」。
			Duel.ConfirmCards(1-tp,g)
		end
	end
end
