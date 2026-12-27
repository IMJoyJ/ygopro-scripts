--シンデレラ
-- 效果：
-- 这个卡名的①的效果1回合只能使用1次。
-- ①：这张卡召唤·特殊召唤成功的场合才能发动。从手卡·卡组把1只「南瓜马车」特殊召唤。场地区域有「急流山的金宫」存在的场合，可以再从卡组把1张「水晶鞋」给这张卡装备。
-- ②：这张卡直接攻击给与对方战斗伤害时，以这张卡装备的1张「水晶鞋」和场上1只表侧表示怪兽为对象才能发动。那张「水晶鞋」给那只怪兽装备。
function c78527720.initial_effect(c)
	-- 为「灰姑娘」声明相关记述卡名：「急流山的金宫」（72283691）。
	aux.AddCodeList(c,72283691)
	-- ①：这张卡召唤·特殊召唤成功的场合才能发动。从手卡·卡组把1只「南瓜马车」特殊召唤。场地区域有「急流山的金宫」存在的场合，可以再从卡组把1张「水晶鞋」给这张卡装备。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(78527720,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_TRIGGER_O+EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetCountLimit(1,78527720)
	e1:SetTarget(c78527720.target)
	e1:SetOperation(c78527720.operation)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e2)
	-- ②：这张卡直接攻击给与对方战斗伤害时，以这张卡装备的1张「水晶鞋」和场上1只表侧表示怪兽为对象才能发动。那张「水晶鞋」给那只怪兽装备。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(78527720,2))
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_BATTLE_DAMAGE)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetCondition(c78527720.eqcon)
	e3:SetTarget(c78527720.eqtg)
	e3:SetOperation(c78527720.eqop)
	c:RegisterEffect(e3)
end
-- 过滤手卡·卡组中卡号为 14512825（「南瓜马车」）且可以被特殊召唤的怪兽。
function c78527720.filter(c,e,tp)
	return c:IsCode(14512825) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 过滤卡组中卡号为 9677699（「水晶鞋」）且可以装备给 ec 的卡。（注：此处漏写了 not c:IsForbidden() 校验，详见第54行缺陷。）
function c78527720.efilter(c,ec)
	return c:IsCode(9677699) and c:CheckEquipTarget(ec)
end
-- ①效果的发动校验：检查自己怪兽区空位以及手卡·卡组是否存在可特殊召唤的「南瓜马车」。
function c78527720.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 校验自己怪兽区是否有至少1个可用空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 校验自己手卡·卡组中是否存在至少1只可特殊召唤的「南瓜马车」。
		and Duel.IsExistingMatchingCard(c78527720.filter,tp,LOCATION_HAND+LOCATION_DECK,0,1,nil,e,tp) end
	-- 设置连锁操作信息：预计从自己手卡·卡组特殊召唤1只怪兽（CATEGORY_SPECIAL_SUMMON）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_DECK)
end
-- ①效果的处理：从手卡·卡组特殊召唤1只「南瓜马车」，若场地区域存在「急流山的金宫」且满足条件，可以再从卡组将1张「水晶鞋」装备给自身。
function c78527720.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 若自己怪兽区已无空位则中止处理。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 提示玩家选择要特殊召唤的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从手卡·卡组选择1只可特殊召唤的「南瓜马车」。
	local g=Duel.SelectMatchingCard(tp,c78527720.filter,tp,LOCATION_HAND+LOCATION_DECK,0,1,1,nil,e,tp)
	-- 若选出卡片并成功将其表侧表示特殊召唤，则继续判断后续装备处理。
	if g:GetCount()>0 and Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)~=0
		-- 检查任意玩家的场地区域是否存在「急流山的金宫」（72283691），且自己魔法与陷阱区有空位。
		and Duel.IsEnvironment(72283691,PLAYER_ALL,LOCATION_FZONE) and Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 检查自己卡组中是否存在可装备给自身 c 的「水晶鞋」。
		and Duel.IsExistingMatchingCard(c78527720.efilter,tp,LOCATION_DECK,0,1,nil,c)
		-- 检查自身仍与本效果关联且表侧表示，并询问玩家是否装备「水晶鞋」。
		and c:IsRelateToEffect(e) and c:IsFaceup() and Duel.SelectYesNo(tp,aux.Stringid(78527720,1)) then  --"是否装备「水晶鞋」？"
		-- 中断效果处理，使装备「水晶鞋」与前面的特殊召唤「南瓜马车」视为不同时处理（Duel.BreakEffect）。
		Duel.BreakEffect()
		-- 提示玩家选择要装备的卡。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
		-- 从自己卡组选择1张「水晶鞋」。
		local eqg=Duel.SelectMatchingCard(tp,c78527720.efilter,tp,LOCATION_DECK,0,1,1,nil,c)
		-- 【缺陷/YGO382】将卡组中的「水晶鞋」通过 Duel.Equip 置入场上，但 efilter 缺少 not c:IsForbidden() 校验；因 ocgcore 的 field::equip 与 CheckEquipTarget 均不检查 STATUS_FORBIDDEN，当「水晶鞋」被禁止令宣言时仍会被非法从卡组装备（违背裁定 fid=14185/14310）。正确做法：在 efilter 中补充 and not c:IsForbidden()。
		Duel.Equip(tp,eqg:GetFirst(),c)
	end
end
-- ②效果的发动条件：对对方造成战斗伤害且当前无攻击对象（即直接攻击）。
function c78527720.eqcon(e,tp,eg,ep,ev,re,r,rp)
	-- 确认战斗伤害承受者为对方且这次攻击为直接攻击（Duel.GetAttackTarget()==nil）。
	return ep~=tp and Duel.GetAttackTarget()==nil
end
-- 过滤这张卡自身装备着的「水晶鞋」，且场上存在另一只可由该「水晶鞋」装备的表侧表示怪兽。
function c78527720.eqfilter(c,tc,tp)
	return c:IsCode(9677699) and tc:GetEquipGroup():IsContains(c)
		-- 检查双方怪兽区是否存在除原装备怪兽外、可被该「水晶鞋」装备的表侧表示怪兽。
		and Duel.IsExistingTarget(c78527720.eqtfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,tc,c)
end
-- 过滤场上表侧表示且可以成为装备卡 ec 的合法装备对象的怪兽。
function c78527720.eqtfilter(c,ec)
	return c:IsFaceup() and ec:CheckEquipTarget(c)
end
-- ②效果的发动校验与取对象：依次选择自身装备的1张「水晶鞋」和场上另一只表侧表示怪兽作为对象。
function c78527720.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return false end
	local c=e:GetHandler()
	-- 发动前校验自己魔法与陷阱区是否存在满足条件的已装备「水晶鞋」。
	if chk==0 then return Duel.IsExistingTarget(c78527720.eqfilter,tp,LOCATION_SZONE,0,1,nil,c,tp) end
	-- 提示玩家选择要移转的装备卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让玩家选择自身装备的1张「水晶鞋」作为第1个对象并保存到 LabelObject。
	local tc=Duel.SelectTarget(tp,c78527720.eqfilter,tp,LOCATION_SZONE,0,1,1,nil,c,tp):GetFirst()
	e:SetLabelObject(tc)
	-- 提示玩家选择要装备的对象怪兽。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让玩家选择双方怪兽区除自身外1只满足条件的表侧表示怪兽作为第2个对象。
	Duel.SelectTarget(tp,c78527720.eqtfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,c,tc)
end
-- ②效果的处理：获取两个对象并确认二者均表侧表示且仍与本效果关联，然后把「水晶鞋」移转装备给另一只怪兽。
function c78527720.eqop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次连锁的两个对象卡片组。
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
	local tc=g:GetFirst()
	local sc=g:GetNext()
	if tc:IsFacedown() or not tc:IsRelateToEffect(e)
		or sc:IsFacedown() or not sc:IsRelateToEffect(e) then return end
	local ec=e:GetLabelObject()
	if tc==ec then tc=sc end
	-- 将对象「水晶鞋」ec 重新装备给目标怪兽 tc。
	Duel.Equip(tp,ec,tc)
end
