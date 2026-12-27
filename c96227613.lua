--覇王門零
-- 效果：
-- ←0 【灵摆】 0→
-- ①：自己场上有「霸王龙 扎克」存在的场合，自己受到的全部伤害变成0。
-- ②：1回合1次，另一边的自己的灵摆区域有「霸王门 无限」存在的场合才能发动。自己的灵摆区域2张卡破坏，从卡组把1张「融合」魔法卡加入手卡。
-- 【怪兽效果】
-- ①：1回合1次，以这张卡以外的自己场上1张表侧表示卡为对象才能发动。那张卡和这张卡破坏，把1只龙族融合怪兽或者龙族同调怪兽从额外卡组特殊召唤。这个效果特殊召唤的怪兽的攻击力·守备力变成0，效果无效化，不能作为同调·超量召唤的素材。
-- ②：怪兽区域的这张卡被战斗·效果破坏的场合才能发动。这张卡在自己的灵摆区域放置。
function c96227613.initial_effect(c)
	-- 注册卡名记述关联：记录本卡文本中记载了「霸王龙 扎克」(13331639)
	aux.AddCodeList(c,13331639)
	-- 为这张卡添加灵摆怪兽属性（包括灵摆召唤及作为灵摆魔法卡发动的处理）
	aux.EnablePendulumAttribute(c)
	-- 灵摆①：①：自己场上有「霸王龙 扎克」存在的场合，自己受到的全部伤害变成0。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CHANGE_DAMAGE)
	e1:SetRange(LOCATION_PZONE)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetTargetRange(1,0)
	e1:SetCondition(c96227613.ndcon)
	e1:SetValue(0)
	c:RegisterEffect(e1)
	local e0=e1:Clone()
	e0:SetCode(EFFECT_NO_EFFECT_DAMAGE)
	c:RegisterEffect(e0)
	-- 灵摆②：②：1回合1次，另一边的自己的灵摆区域有「霸王门 无限」存在的场合才能发动。自己的灵摆区域2张卡破坏，从卡组把1张「融合」魔法卡加入手卡。（注意：此处 e2:SetCategory 漏写了 CATEGORY_DESTROY，详见第77行诊断注释）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(96227613,0))
	e2:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_PZONE)
	e2:SetCountLimit(1)
	e2:SetCondition(c96227613.thcon)
	e2:SetTarget(c96227613.thtg)
	e2:SetOperation(c96227613.thop)
	c:RegisterEffect(e2)
	-- 怪兽①：①：1回合1次，以这张卡以外的自己场上1张表侧表示卡为对象才能发动。那张卡和这张卡破坏，把1只龙族融合怪兽或者龙族同调怪兽从额外卡组特殊召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(96227613,1))
	e3:SetCategory(CATEGORY_DESTROY+CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_MZONE)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetCountLimit(1)
	e3:SetTarget(c96227613.sptg)
	e3:SetOperation(c96227613.spop)
	c:RegisterEffect(e3)
	-- 怪兽②：②：怪兽区域的这张卡被战斗·效果破坏的场合才能发动。这张卡在自己的灵摆区域放置。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(96227613,2))
	e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e4:SetCode(EVENT_DESTROYED)
	e4:SetProperty(EFFECT_FLAG_DELAY)
	e4:SetCondition(c96227613.pencon)
	e4:SetTarget(c96227613.pentg)
	e4:SetOperation(c96227613.penop)
	c:RegisterEffect(e4)
end
-- 过滤条件：判断卡片c是否为表侧表示且卡号为「霸王龙 扎克」(13331639)
function c96227613.ndcfilter(c)
	return c:IsFaceup() and c:IsCode(13331639)
end
-- 灵摆①生效条件：判断自己场上是否存在表侧表示的「霸王龙 扎克」
function c96227613.ndcon(e)
	-- 检查自己场上(LOCATION_ONFIELD)是否存在满足c96227613.ndcfilter的卡
	return Duel.IsExistingMatchingCard(c96227613.ndcfilter,e:GetHandlerPlayer(),LOCATION_ONFIELD,0,1,nil)
end
-- 灵摆②发动条件：判断另一边的自己灵摆区域是否存在「霸王门 无限」(22211622)
function c96227613.thcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己灵摆区域除去自身以外是否存在卡号为22211622(霸王门 无限)的卡
	return Duel.IsExistingMatchingCard(Card.IsCode,tp,LOCATION_PZONE,0,1,e:GetHandler(),22211622)
end
-- 检索过滤条件：判断卡片c是否为卡名含有「融合」(0x46)字段且能够加入手卡的魔法卡
function c96227613.thfilter(c)
	return c:IsType(TYPE_SPELL) and c:IsSetCard(0x46) and c:IsAbleToHand()
end
-- 灵摆②发动时检查与信息登记：确认卡组有可检索的「融合」魔法卡，并登记破坏灵摆区2张卡与从卡组检索1张卡的操作信息
function c96227613.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己卡组是否存在满足c96227613.thfilter的卡
	if chk==0 then return Duel.IsExistingMatchingCard(c96227613.thfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 获取自己灵摆区域的全部卡片组g
	local g=Duel.GetFieldGroup(tp,LOCATION_PZONE,0)
	-- 登记操作信息：预计破坏自己灵摆区域的2张卡g
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,2,0,0)
	-- 登记操作信息：预计从自己卡组把1张卡加入手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- 灵摆②效果处理：若自身仍与效果关联且自己灵摆区域有2张卡，则将这2张卡破坏，成功破坏2张后从卡组把1张「融合」魔法卡加入手卡并展示
function c96227613.thop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 获取自己灵摆区域的全部卡片组g
	local g=Duel.GetFieldGroup(tp,LOCATION_PZONE,0)
	if g:GetCount()<2 then return end
	-- 【真实缺陷 / YGO402】此处执行 Duel.Destroy(g,REASON_EFFECT) 破坏自己灵摆区域的2张卡，且 thtg 中已调用 Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,2,0,0)，但 e2:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH) 漏写了 CATEGORY_DESTROY。影响：依赖 Effect:IsHasCategory(CATEGORY_DESTROY) 的效果判定（如部分对应破坏效果的连锁检测及AI判断）会漏判。正确思路：将第26行改为 e2:SetCategory(CATEGORY_DESTROY+CATEGORY_TOHAND+CATEGORY_SEARCH)。
	if Duel.Destroy(g,REASON_EFFECT)==2 then
		-- 向自己玩家发送选择卡片的提示信息（请选择要加入手牌的卡）
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
		-- 从自己卡组选择1张满足c96227613.thfilter的卡
		local sg=Duel.SelectMatchingCard(tp,c96227613.thfilter,tp,LOCATION_DECK,0,1,1,nil)
		if sg:GetCount()>0 then
			-- 将选中的卡以效果原因加入持有者手卡
			Duel.SendtoHand(sg,nil,REASON_EFFECT)
			-- 向对方玩家展示刚加入手卡的卡片
			Duel.ConfirmCards(1-tp,sg)
		end
	end
end
-- 怪兽①取对象过滤：卡片c须为表侧表示，且假设c与自身ec离场后额外卡组存在可特殊召唤的龙族融合或同调怪兽
function c96227613.desfilter(c,ec,e,tp)
	-- 检查卡片c表侧表示且额外卡组存在满足c96227613.spfilter的怪兽（计算离场后可用额外格子时传入Group.FromCards(c,ec)）
	return c:IsFaceup() and Duel.IsExistingMatchingCard(c96227613.spfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,Group.FromCards(c,ec))
end
-- 怪兽①特召过滤：龙族融合或同调怪兽，可被该效果正常特殊召唤，且离场集合mg空出的额外怪兽区可用位置大于0
function c96227613.spfilter(c,e,tp,mg)
	return c:IsType(TYPE_FUSION+TYPE_SYNCHRO) and c:IsRace(RACE_DRAGON) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
		-- 检查假设移除mg后将卡片c从额外卡组特殊召唤到tp场上的可用格子数是否大于0
		and Duel.GetLocationCountFromEx(tp,tp,mg,c)>0
end
-- 怪兽①发动时处理：选择自身以外的自己场上1张表侧表示卡作为对象，并登记破坏2张卡与从额外卡组特召1只怪兽的操作信息
function c96227613.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	if chkc then return chkc:IsOnField() and chkc:IsControler(tp) and c96227613.desfilter(chkc,c,e,tp) and chkc~=c end
	-- 检查自己场上除去自身以外是否存在可成为对象且满足c96227613.desfilter的卡
	if chk==0 then return Duel.IsExistingTarget(c96227613.desfilter,tp,LOCATION_ONFIELD,0,1,c,c,e,tp) end
	-- 向自己玩家发送选择破坏对象的提示信息（请选择要破坏的卡）
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 从自己场上除去自身以外选择1张满足c96227613.desfilter的卡并设为当前连锁对象
	local g=Duel.SelectTarget(tp,c96227613.desfilter,tp,LOCATION_ONFIELD,0,1,1,c,c,e,tp)
	g:AddCard(c)
	-- 登记操作信息：预计破坏对象卡与自身共2张卡
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,2,0,0)
	-- 登记操作信息：预计从自己额外卡组特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- 怪兽①效果处理：破坏自身与对象卡，若成功破坏2张则从额外卡组特召1只龙族融合/同调怪兽，使其效果无效化、攻守变成0且不能作为同调·超量素材
function c96227613.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁的唯一对象卡tc
	local tc=Duel.GetFirstTarget()
	if not c:IsRelateToEffect(e) or not tc:IsRelateToEffect(e) then return end
	local dg=Group.FromCards(c,tc)
	-- 以效果原因破坏自身与对象卡组成的卡片组dg，若实际破坏数量等于2则继续后续特召处理
	if Duel.Destroy(dg,REASON_EFFECT)==2 then
		-- 向自己玩家发送选择特殊召唤怪兽的提示信息（请选择要特殊召唤的卡）
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 从自己额外卡组选择1只满足c96227613.spfilter的怪兽（此时dg已破坏离场，传入nil）
		local g=Duel.SelectMatchingCard(tp,c96227613.spfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp,nil)
		if g:GetCount()==0 then return end
		local sc=g:GetFirst()
		-- 以表侧表示将选中的怪兽sc开始分步特殊召唤（后续需调用SpecialSummonComplete完成）
		if Duel.SpecialSummonStep(sc,0,tp,tp,false,false,POS_FACEUP) then
			-- 这个效果特殊召唤的怪兽的……效果无效化（注册EFFECT_DISABLE使怪兽自身效果无效）
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_DISABLE)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			sc:RegisterEffect(e1,true)
			-- 这个效果特殊召唤的怪兽的……效果无效化（注册EFFECT_DISABLE_EFFECT使发动的效果无效，并设RESET_TURN_SET）
			local e2=Effect.CreateEffect(c)
			e2:SetType(EFFECT_TYPE_SINGLE)
			e2:SetCode(EFFECT_DISABLE_EFFECT)
			e2:SetValue(RESET_TURN_SET)
			e2:SetReset(RESET_EVENT+RESETS_STANDARD)
			sc:RegisterEffect(e2,true)
			-- 这个效果特殊召唤的怪兽的攻击力·守备力变成0，不能作为同调·超量召唤的素材；以及怪兽②：怪兽区域的这张卡被战斗·效果破坏的场合才能发动。这张卡在自己的灵摆区域放置。
			local e3=Effect.CreateEffect(c)
			e3:SetType(EFFECT_TYPE_SINGLE)
			e3:SetCode(EFFECT_SET_ATTACK_FINAL)
			e3:SetValue(0)
			e3:SetReset(RESET_EVENT+RESETS_STANDARD)
			sc:RegisterEffect(e3,true)
			local e4=e3:Clone()
			e4:SetCode(EFFECT_SET_DEFENSE_FINAL)
			sc:RegisterEffect(e4,true)
			local e5=e3:Clone()
			e5:SetCode(EFFECT_CANNOT_BE_SYNCHRO_MATERIAL)
			e5:SetValue(1)
			sc:RegisterEffect(e5,true)
			local e6=e5:Clone()
			e6:SetCode(EFFECT_CANNOT_BE_XYZ_MATERIAL)
			sc:RegisterEffect(e6,true)
		end
		-- 完成分步特殊召唤，使刚注册的效果与特召事件正式结算
		Duel.SpecialSummonComplete()
	end
end
-- 怪兽②发动条件：这张卡被破坏前的原位置须为怪兽区域(LOCATION_MZONE)且当前处于表侧表示（额外卡组表侧）
function c96227613.pencon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsPreviousLocation(LOCATION_MZONE) and c:IsFaceup()
end
-- 怪兽②发动时检查：确认自己左右灵摆区域至少有1个空位可用
function c96227613.pentg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己灵摆区域序号0或1至少有一处可用空位
	if chk==0 then return Duel.CheckLocation(tp,LOCATION_PZONE,0) or Duel.CheckLocation(tp,LOCATION_PZONE,1) end
end
-- 怪兽②效果处理：若这张卡仍与效果关联，则将其以表侧表示移动到自己的灵摆区域
function c96227613.penop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 将这张卡以表侧表示移动至自己的灵摆区域(LOCATION_PZONE)并立即生效
		Duel.MoveToField(c,tp,tp,LOCATION_PZONE,POS_FACEUP,true)
	end
end
