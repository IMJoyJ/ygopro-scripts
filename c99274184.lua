--クリストロン・インパクト
-- 效果：
-- ①：以除外的1只自己的「水晶机巧」怪兽为对象才能发动。那只怪兽特殊召唤，对方场上有表侧表示怪兽存在的场合，那些对方怪兽的守备力变成0。
-- ②：自己场上的「水晶机巧」怪兽为对象的魔法·陷阱·怪兽的效果发动时，把墓地的这张卡除外才能发动。那个效果无效。这个效果在这张卡送去墓地的回合不能发动。
function c99274184.initial_effect(c)
	-- ①：以除外的1只自己的「水晶机巧」怪兽为对象才能发动。那只怪兽特殊召唤，对方场上有表侧表示怪兽存在的场合，那些对方怪兽的守备力变成0。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(c99274184.target)
	e1:SetOperation(c99274184.activate)
	c:RegisterEffect(e1)
	-- ②：自己场上的「水晶机巧」怪兽为对象的魔法·陷阱·怪兽的效果发动时，把墓地的这张卡除外才能发动。那个效果无效。这个效果在这张卡送去墓地的回合不能发动。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(99274184,0))
	-- 【脚本缺陷/YGO402】效果②及其disop仅执行Duel.NegateEffect(ev)无效效果，distg也仅设置CATEGORY_DISABLE，卡文并无破坏效果；此处多声明了CATEGORY_DESTROY（疑似模板残留/分类写错），会污染该效果的分类标志，可能影响依赖CATEGORY_DESTROY判定的卡效或AI评估，应改为e2:SetCategory(CATEGORY_DISABLE)。
	e2:SetCategory(CATEGORY_DISABLE+CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_CHAINING)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCondition(c99274184.discon)
	-- 设置效果②的发动代价为将墓地的这张卡表侧除外（aux.bfgcost）。
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(c99274184.distg)
	e2:SetOperation(c99274184.disop)
	c:RegisterEffect(e2)
end
-- 过滤函数：筛选处于表侧表示、卡名带有「水晶机巧」（0xea）字段且可按当前效果特殊召唤的怪兽。
function c99274184.filter(c,e,tp)
	return c:IsFaceup() and c:IsSetCard(0xea) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 效果①的对象检查与选择函数：在chkc阶段校验对象是否为自己除外区满足filter的卡；在chk==0阶段校验自己主要怪兽区有空位且存在可作对象的卡。
function c99274184.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_REMOVED) and c99274184.filter(chkc,e,tp) end
	-- 检查自己主要怪兽区是否至少有1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己除外区是否存在至少1只满足filter且可成为效果对象的怪兽。
		and Duel.IsExistingTarget(c99274184.filter,tp,LOCATION_REMOVED,0,1,nil,e,tp) end
	-- 向自己玩家发送提示信息，说明接下来要选择特殊召唤的怪兽。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从自己除外区选择1只满足filter的怪兽，并设为本连锁的效果对象。
	local g=Duel.SelectTarget(tp,c99274184.filter,tp,LOCATION_REMOVED,0,1,1,nil,e,tp)
	-- 设置当前连锁的特殊召唤操作信息，目标为选定的怪兽组g、数量为1。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- 效果①的处理函数：若对象仍与效果有联系则特殊召唤之，成功后将对方场上全部表侧表示怪兽的守备力变为0。
function c99274184.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取效果①发动时选定的第1张对象怪兽。
	local tc=Duel.GetFirstTarget()
	-- 确认对象怪兽仍与本效果有联系，并将其以表侧表示特殊召唤到自己场上，且确认特殊召唤成功。
	if tc:IsRelateToEffect(e) and Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)~=0 then
		-- 获取对方场上全部表侧表示怪兽组成的卡片组。
		local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,0,LOCATION_MZONE,nil)
		if g:GetCount()>0 then
			local sc=g:GetFirst()
			while sc do
				-- 对方场上有表侧表示怪兽存在的场合，那些对方怪兽的守备力变成0。
				local e1=Effect.CreateEffect(e:GetHandler())
				e1:SetType(EFFECT_TYPE_SINGLE)
				e1:SetCode(EFFECT_SET_DEFENSE_FINAL)
				e1:SetValue(0)
				e1:SetReset(RESET_EVENT+RESETS_STANDARD)
				sc:RegisterEffect(e1)
				sc=g:GetNext()
			end
		end
	end
end
-- 过滤函数：筛选位于自己主要怪兽区、表侧表示且属于「水晶机巧」（0xea）字段的怪兽。
function c99274184.tgfilter(c,tp)
	return c:IsFaceup() and c:IsLocation(LOCATION_MZONE) and c:IsControler(tp) and c:IsSetCard(0xea)
end
-- 效果②的发动条件函数：要求连锁效果取对象、对象中包含自己场上的「水晶机巧」怪兽、该连锁可被无效，且本卡非送去墓地的当回合（或经由RETURN方式回到墓地）。
function c99274184.discon(e,tp,eg,ep,ev,re,r,rp)
	if not re:IsHasProperty(EFFECT_FLAG_CARD_TARGET) then return false end
	-- 获取被连锁效果ev的所有对象卡片组。
	local tg=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS)
	-- 判断对象组存在且包含至少1只满足tgfilter的自己场上「水晶机巧」怪兽，同时该连锁可被无效且满足aux.exccon的非入墓当回合限制。
	return tg and tg:IsExists(c99274184.tgfilter,1,nil,tp) and Duel.IsChainDisablable(ev) and aux.exccon(e)
end
-- 效果②的target函数：始终返回true以允许发动，并登记无效效果的操作信息。
function c99274184.distg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置当前连锁的操作信息，声明将对eg（被连锁的那1张卡）执行CATEGORY_DISABLE。
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,eg,1,0,0)
end
-- 效果②的处理函数：将连锁ev的效果无效。
function c99274184.disop(e,tp,eg,ep,ev,re,r,rp)
	-- 使连锁序号ev对应的效果无效。
	Duel.NegateEffect(ev)
end
