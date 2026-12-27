--ウォークライ・オーディール
-- 效果：
-- ①：「战吼试炼」在自己场上只能有1张表侧表示存在。
-- ②：作为这张卡的发动时的效果处理，给这张卡放置3个指示物。
-- ③：自己的「战吼」怪兽战斗破坏对方怪兽送去对方墓地时才能发动。这张卡1个指示物取除，自己从卡组抽1张。这个效果让这张卡的指示物全部被取除的场合，这张卡送去墓地。
function c71331215.initial_effect(c)
	c:EnableCounterPermit(0x5a,LOCATION_SZONE)
	c:SetUniqueOnField(1,0,71331215)
	-- ②：作为这张卡的发动时的效果处理，给这张卡放置3个指示物。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_COUNTER)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(c71331215.target)
	e1:SetOperation(c71331215.activate)
	c:RegisterEffect(e1)
	-- ③：自己的「战吼」怪兽战斗破坏对方怪兽送去对方墓地时才能发动。这张卡1个指示物取除，自己从卡组抽1张。这个效果让这张卡的指示物全部被取除的场合，这张卡送去墓地。（注：YGO402真实缺陷——e2:SetCategory仅设了CATEGORY_DRAW而漏标了CATEGORY_TOGRAVE，且drcon漏判tc:IsControler(1-tp)）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(71331215,0))
	e2:SetCategory(CATEGORY_DRAW)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_BATTLE_DESTROYED)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCondition(c71331215.drcon)
	e2:SetTarget(c71331215.drtg)
	e2:SetOperation(c71331215.drop)
	c:RegisterEffect(e2)
end
-- 定义发动时target函数，检查是否能向这张卡放置3个0x5a指示物
function c71331215.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查（chk==0）：确认玩家tp可以向这张卡放置3个0x5a指示物
	if chk==0 then return Duel.IsCanAddCounter(tp,0x5a,3,e:GetHandler()) end
end
-- 定义发动时activate函数，给这张卡放置3个0x5a指示物
function c71331215.activate(e,tp,eg,ep,ev,re,r,rp)
	e:GetHandler():AddCounter(0x5a,3)
end
-- 定义③效果condition函数drcon：检查是否只有1只怪兽因战斗破坏进入墓地且战斗对手是自己的「战吼」（0x15f）怪兽（注：细微缺陷——未校验tc:IsControler(1-tp)，在控制权转移等场景下若破坏了对方控制的己方怪兽送入己方墓地也会误触发）
function c71331215.drcon(e,tp,eg,ep,ev,re,r,rp)
	local tc=eg:GetFirst()
	local at=tc:GetBattleTarget()
	return eg:GetCount()==1 and tc:IsLocation(LOCATION_GRAVE) and tc:IsReason(REASON_BATTLE)
		and at:IsRelateToBattle() and at:IsControler(tp) and at:IsSetCard(0x15f)
end
-- 定义③效果target函数drtg：检查能否取除1个指示物且自己能抽1张卡，设置抽卡对象玩家与参数并登记抽卡操作信息
function c71331215.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查（chk==0）：确认这张卡可取除1个0x5a指示物且自己可以效果抽1张卡
	if chk==0 then return e:GetHandler():IsCanRemoveCounter(tp,0x5a,1,REASON_EFFECT) and Duel.IsPlayerCanDraw(tp,1) end
	-- 将当前连锁的对象玩家设置为tp
	Duel.SetTargetPlayer(tp)
	-- 将当前连锁的对象参数设置为1（抽卡数量）
	Duel.SetTargetParam(1)
	-- 登记连锁操作信息：预计玩家tp从卡组抽1张卡
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
-- 定义③效果operation函数drop：取除1个指示物并抽1张卡，若指示物归零则将这张卡送去墓地
function c71331215.drop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) and c:RemoveCounter(tp,0x5a,1,REASON_EFFECT) then
		-- 从当前连锁信息中取出对象玩家p与抽卡数量d
		local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
		-- 以效果原因让玩家p抽d张卡，并在实际抽到卡且这张卡上0x5a指示物数量变为0时进入送墓分支
		if Duel.Draw(p,d,REASON_EFFECT)~=0 and c:GetCounter(0x5a)==0 then
			-- 以效果原因将这张卡自身送去墓地（缺陷/YGO402：e2:SetCategory未包含CATEGORY_TOGRAVE，虽仅在指示物归零分支执行，但仍应补上CATEGORY_TOGRAVE以准确声明效果分类）
			Duel.SendtoGrave(c,REASON_EFFECT)
		end
	end
end
